Scriptname HEI_ArrestPowerEffect extends ActiveMagicEffect
{Lesser power: cuffs whoever is under the crosshair.}

HEI_Main Property Main Auto
Actor Property PlayerRef Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	If akTarget && akTarget.GetDistance(PlayerRef) < 350.0
		Main.TryCuff(akTarget)
	EndIf
EndEvent
