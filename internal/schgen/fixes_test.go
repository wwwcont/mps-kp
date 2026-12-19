package schgen

import (
	"math"
	"strings"
	"testing"
)

func TestFixes(t *testing.T) {
	lib, err := LoadLib("../../masters/lib/mps.kicad_sym")
	if err != nil {
		t.Fatal(err)
	}
	v := variants[3] // ТЗ-2026, дешифратор
	v.Fixes = &Fixes{
		Values:   map[string]string{"R10": "300"},
		BOMNotes: map[string]string{"DD8": "ОЗУ двухпортовое"},
		NoteAdd:  []string{"Резисторы R10–R17 — С2-33Н."},
		Move:     map[string][2]float64{"note": {0, 2.54}},
	}
	sh := Build(lib, v, "fix")
	if len(sh.FixErrs) > 0 {
		t.Fatalf("ошибки правок: %v", sh.FixErrs)
	}
	src := sh.String()
	if !strings.Contains(src, `"Value" "300"`) {
		t.Error("значение R10 на листе не поменялось")
	}
	if !strings.Contains(src, "5. Резисторы R10–R17 — С2-33Н.") {
		t.Error("строки в «Примечании» нет")
	}
	var r10, dd8 bool
	for _, l := range sh.BOM(true) {
		if strings.Contains(l.Refs, "R10") && strings.Contains(l.Name, "300 Ом") {
			r10 = true
		}
		if l.Refs == "DD8" && l.Note == "ОЗУ двухпортовое" {
			dd8 = true
		}
	}
	if !r10 || !dd8 {
		t.Errorf("перечень без правок: R10 %v, DD8 %v", r10, dd8)
	}

	v.Fixes = &Fixes{Values: map[string]string{"R99": "1 к"}, Move: map[string][2]float64{"kb": {1, 1}}}
	sh = Build(lib, v, "fix")
	if len(sh.FixErrs) != 2 {
		t.Errorf("ждём 2 ошибки (R99, move kb), есть %v", sh.FixErrs)
	}
	if !strings.Contains(strings.Join(sh.FixErrs, " "), "power_conn") {
		t.Errorf("подсказка допустимых move не содержит power_conn: %v", sh.FixErrs)
	}
}

func TestFixesNoteReplace(t *testing.T) {
	lib, err := LoadLib("../../masters/lib/mps.kicad_sym")
	if err != nil {
		t.Fatal(err)
	}
	v := variants[3]
	v.Fixes = &Fixes{NoteReplace: map[string]string{"Неиспользуемые входы к GND: ": ""}}
	sh := Build(lib, v, "fix-note")
	src := sh.String()
	if strings.Contains(src, "Неиспользуемые входы") {
		t.Error("запрещённая фраза осталась в «Примечании»")
	}
	if !strings.Contains(src, "3. DD5 выв.") {
		t.Error("остальной текст пункта 3 потерян или изменён")
	}

	v.Fixes = &Fixes{NoteReplace: map[string]string{"такого текста нет": ""}}
	if sh := Build(lib, v, "fix-note-missing"); len(sh.FixErrs) != 1 {
		t.Errorf("замена отсутствующего текста должна дать одну ошибку, есть %v", sh.FixErrs)
	}

	v.Fixes = &Fixes{NoteReplace: map[string]string{"": "ошибка"}}
	if sh := Build(lib, v, "fix-note-empty"); len(sh.FixErrs) != 1 {
		t.Errorf("пустой исходный фрагмент должен дать одну ошибку, есть %v", sh.FixErrs)
	}
}

func TestFixesPowerConnMove(t *testing.T) {
	lib, err := LoadLib("../../masters/lib/mps.kicad_sym")
	if err != nil {
		t.Fatal(err)
	}
	v := variants[3]
	base := Build(lib, v, "fix-power-base")
	v.Fixes = &Fixes{Move: map[string][2]float64{"power_conn": {-33.02, 0}}}
	moved := Build(lib, v, "fix-power-moved")
	if len(moved.FixErrs) > 0 {
		t.Fatalf("ошибки правок: %v", moved.FixErrs)
	}
	if got := moved.Roles["xsPwr"].At.X - base.Roles["xsPwr"].At.X; math.Abs(got+33.02) > 0.001 {
		t.Errorf("XS1 сдвинут на %.2f мм вместо −33,02 мм", got)
	}
	if got := moved.Roles["xsPwr"].At.X - moved.Roles["filter11"].At.X; math.Abs(got-12.7) > 0.001 {
		t.Errorf("XS1 должен стоять в 12,7 мм от последнего фильтра, получено %.2f мм", got)
	}
	if moved.Roles["filter0"].At != base.Roles["filter0"].At {
		t.Error("конденсаторы питания не должны двигаться вместе с XS1")
	}
	if got := moved.Roles["xsPwr"].Pin("2").X - base.Roles["xsPwr"].Pin("2").X; math.Abs(got+33.02) > 0.001 {
		t.Errorf("вывод XS1.2 сдвинут на %.2f мм вместо −33,02 мм", got)
	}
}

func TestFixesPowerConnMoveYHasNoDiagonalWires(t *testing.T) {
	lib, err := LoadLib("../../masters/lib/mps.kicad_sym")
	if err != nil {
		t.Fatal(err)
	}
	v := variants[3]
	v.Fixes = &Fixes{Move: map[string][2]float64{"power_conn": {-33.02, 2.54}}}
	sh := Build(lib, v, "fix-power-y")
	_ = sh.String()
	for _, w := range sh.wires {
		if abs(w[0].X-w[1].X) > 0.01 && abs(w[0].Y-w[1].Y) > 0.01 {
			t.Errorf("после сдвига XS1 по Y появился диагональный провод: %v", w)
		}
	}
}
