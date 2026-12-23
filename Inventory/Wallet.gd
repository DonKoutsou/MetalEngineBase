extends Resource

class_name Wallet

signal OnFundsUpdated(NewF : float)
signal OnFundsAdded(Amm : float)

@export var Funds : float

func AddFunds(Amm : float) -> void:
	Funds += Amm
	OnFundsUpdated.emit(Funds)
	OnFundsAdded.emit(Amm)

func SetFunds(Amm : float) -> void:
	Funds = Amm
	OnFundsUpdated.emit(Funds)
