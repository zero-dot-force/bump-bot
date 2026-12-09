package widgetlib

import "testing"

func TestParse(t *testing.T) {
	m, err := Parse("a@1")
	if err != nil || m.Name != "a" || m.Version != "1" {
		t.Fatalf("got %+v, %v", m, err)
	}
}
