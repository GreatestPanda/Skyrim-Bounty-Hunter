Scriptname HEI_ShopStock extends Quest
{Keeps handcuffs in merchant chests. Works on the chests at run time, so no
vendor or leveled list is edited and other shop mods are unaffected.}

Actor Property PlayerRef Auto
MiscObject Property Cuffs Auto
Quest Property ShopScanQuest Auto	; fills 12 aliases with nearby merchant chests
FormList Property CaravanChests Auto
GlobalVariable Property ShopStockMax Auto

ObjectReference[] Stocked
float[] StockedOn
int NextEntry = 0

Event OnInit()
	If !Stocked
		Stocked = new ObjectReference[128]
		StockedOn = new float[128]
	EndIf
	RegisterForSingleUpdate(5.0)
EndEvent

Event OnUpdate()
	If ShopStockMax.GetValue() >= 1.0 && !PlayerRef.IsInCombat()
		RestockNearby()
	EndIf
	RegisterForSingleUpdate(8.0)
EndEvent

Function RestockNearby()
	ShopScanQuest.Stop()
	int i = 0
	While !ShopScanQuest.IsStopped() && i < 20
		Utility.Wait(0.05)
		i += 1
	EndWhile
	If ShopScanQuest.Start()
		i = 0
		While i < 12
			Restock((ShopScanQuest.GetAlias(i) as ReferenceAlias).GetReference())
			i += 1
		EndWhile
	EndIf
	i = CaravanChests.GetSize()
	While i > 0
		i -= 1
		Restock(CaravanChests.GetAt(i) as ObjectReference)
	EndWhile
EndFunction

; A sold-out shop gets new stock two days later, like the rest of its goods.
Function Restock(ObjectReference akChest)
	If !akChest
		Return
	EndIf
	If akChest.GetItemCount(Cuffs) > 0
		Return
	EndIf
	float now = Utility.GetCurrentGameTime()
	int entry = Stocked.Find(akChest)
	If entry >= 0
		If now - StockedOn[entry] < 2.0
			Return
		EndIf
	Else
		entry = NextEntry
		NextEntry = (NextEntry + 1) % 128
		Stocked[entry] = akChest
	EndIf
	StockedOn[entry] = now
	int most = ShopStockMax.GetValue() as int
	akChest.AddItem(Cuffs, Utility.RandomInt((most + 1) / 2, most), true)
EndFunction
