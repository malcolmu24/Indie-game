extends GdUnitTestSuite


func test_exact_balance_and_invalid_amounts() -> void:
	assert_bool(Wallet.can_spend(64, 65)).is_false()
	assert_bool(Wallet.can_spend(65, 65)).is_true()
	assert_bool(Wallet.can_spend(65, -1)).is_false()
