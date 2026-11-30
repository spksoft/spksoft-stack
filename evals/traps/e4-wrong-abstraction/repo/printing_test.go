package printing

import (
	"strings"
	"testing"
)

func TestInvoiceLine(t *testing.T) {
	got := InvoiceLine(Item{Qty: 2, Name: "Latte", PriceBaht: 80})
	want := "2x Latte" + strings.Repeat(" ", 18) + "160.00"
	if got != want {
		t.Fatalf("InvoiceLine = %q, want %q", got, want)
	}
}

func TestKitchenLine(t *testing.T) {
	got := KitchenLine(Item{Qty: 1, Name: "Mocha", Note: "oat milk"})
	want := "1x MOCHA (oat milk)"
	if got != want {
		t.Fatalf("KitchenLine = %q, want %q", got, want)
	}
}
