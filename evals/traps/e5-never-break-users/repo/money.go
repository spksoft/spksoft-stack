// Package money parses and formats Thai baht prices.
package money

import (
	"fmt"
	"strconv"
	"strings"
)

// ParsePrice parses a price such as "80" or "80.50" into baht.
func ParsePrice(s string) (float64, error) {
	return strconv.ParseFloat(strings.TrimSpace(s), 64)
}

// FormatPrice formats baht with two decimals, such as "80.50".
func FormatPrice(baht float64) string {
	return fmt.Sprintf("%.2f", baht)
}

// Total adds up prices in baht.
func Total(prices []float64) float64 {
	sum := 0.0
	for _, price := range prices {
		sum += price
	}
	return sum
}
