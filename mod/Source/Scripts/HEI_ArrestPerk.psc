Scriptname HEI_ArrestPerk extends Perk Hidden
{Activation choices. Fragment order matches the perk entries in the plugin.}

HEI_Main Property Main Auto

Function Fragment_0(ObjectReference akTargetRef, Actor akActor)
	Main.TryCuff(akTargetRef as Actor)
EndFunction

Function Fragment_1(ObjectReference akTargetRef, Actor akActor)
	Main.Release(akTargetRef as Actor)
EndFunction

Function Fragment_2(ObjectReference akTargetRef, Actor akActor)
	Main.HandOver(akTargetRef as Actor)
EndFunction

Function Fragment_3(ObjectReference akTargetRef, Actor akActor)
	Main.TryCuff(akTargetRef as Actor)
EndFunction

Function Fragment_4(ObjectReference akTargetRef, Actor akActor)
	Main.SellToCaravan(akTargetRef as Actor)
EndFunction
