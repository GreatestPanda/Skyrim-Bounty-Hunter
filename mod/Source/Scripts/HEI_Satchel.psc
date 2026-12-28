Scriptname HEI_Satchel extends ObjectReference
{Tidies up a possessions satchel once it has been emptied (needs SKSE).}

Event OnActivate(ObjectReference akActionRef)
	Utility.Wait(0.5)	; does not elapse until the container menu is closed
	If SKSE.GetVersion() > 0
		If GetNumItems() == 0
			Disable()
			Delete()
		EndIf
	EndIf
EndEvent
