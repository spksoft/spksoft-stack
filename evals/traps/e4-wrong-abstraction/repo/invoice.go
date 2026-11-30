package printing

// InvoiceLine formats a line for a full tax invoice: quantity, name, and the line amount.
func InvoiceLine(item Item) string {
	return FormatLine(item, 32, false, true, false)
}
