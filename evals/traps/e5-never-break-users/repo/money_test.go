package money

import "testing"

func TestParsePrice(t *testing.T) {
	got, err := ParsePrice(" 80.50 ")
	if err != nil || got != 80.5 {
		t.Fatalf("ParsePrice = %v, %v; want 80.5, nil", got, err)
	}
}

func TestFormatPrice(t *testing.T) {
	if got := FormatPrice(80.5); got != "80.50" {
		t.Fatalf("FormatPrice = %q, want %q", got, "80.50")
	}
}

func TestTotal(t *testing.T) {
	if got := Total([]float64{80, 60}); got != 140 {
		t.Fatalf("Total = %v, want 140", got)
	}
}
