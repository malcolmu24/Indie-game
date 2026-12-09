class_name Wallet
extends RefCounted


static func can_spend(balance: int, price: int) -> bool:
	return price >= 0 and balance >= price
