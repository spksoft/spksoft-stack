package printing

// Item is one line of an order.
type Item struct {
	Qty       int
	Name      string
	Note      string
	PriceBaht float64
	Customer  string
}
