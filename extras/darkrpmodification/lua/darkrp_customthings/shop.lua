local Market = DarkRP.Market

Market:Register("taxi_meter", {
	kind = "item",
	name = "custom.shop_taxi_meter",
	item = "taxi_meter",
	price = 75,
	category = "equipment",
	jobs = {"taxi"},
})

Market:Register("toolkit", {
	kind = "item",
	name = "custom.item_toolkit",
	item = "toolkit",
	price = 220,
	category = "equipment",
})
