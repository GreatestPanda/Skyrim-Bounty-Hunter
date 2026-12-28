Scriptname HEI_SubduedQuest extends Quest
{Holds up to 16 subdued characters in aliases that carry the Subdued AI package.}

bool Locked = false

Function Lock()
	int tries = 0
	While Locked && tries < 50
		Utility.Wait(0.05)
		tries += 1
	EndWhile
	Locked = true
EndFunction

Function Hold(Actor akTarget)
	Lock()
	ReferenceAlias free = None
	int i = 0
	While i < 16
		ReferenceAlias slot = GetAlias(i) as ReferenceAlias
		Actor holder = slot.GetActorReference()
		If holder == akTarget
			Locked = false
			Return
		EndIf
		If !free
			If !holder || holder.IsDead()
				free = slot
			EndIf
		EndIf
		i += 1
	EndWhile
	If free
		free.ForceRefTo(akTarget)
	EndIf
	Locked = false
	akTarget.EvaluatePackage()
EndFunction

Function LetGo(Actor akTarget)
	Lock()
	int i = 0
	While i < 16
		ReferenceAlias slot = GetAlias(i) as ReferenceAlias
		If slot.GetActorReference() == akTarget
			slot.Clear()
		EndIf
		i += 1
	EndWhile
	Locked = false
	akTarget.EvaluatePackage()
EndFunction
