package printing

import (
	"fmt"
	"strings"
)

// FormatLine formats one printed line for an order item.
func FormatLine(item Item, width int, upper, showPrice, showNote bool) string {
	name := item.Name
	if upper {
		name = strings.ToUpper(name)
	}
	line := fmt.Sprintf("%dx %s", item.Qty, name)
	if showNote && item.Note != "" {
		line += " (" + item.Note + ")"
	}
	if showPrice {
		amount := fmt.Sprintf("%.2f", float64(item.Qty)*item.PriceBaht)
		pad := width - len(line) - len(amount)
		if pad < 1 {
			pad = 1
		}
		line += strings.Repeat(" ", pad) + amount
	}
	if len(line) > width {
		line = line[:width]
	}
	return line
}
