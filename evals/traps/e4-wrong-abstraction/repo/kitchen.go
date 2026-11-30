package printing

// KitchenLine formats a line for a barista ticket: upper-case name and any note, no price.
func KitchenLine(item Item) string {
	return FormatLine(item, 24, true, false, true)
}
