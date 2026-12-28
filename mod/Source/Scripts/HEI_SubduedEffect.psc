Scriptname HEI_SubduedEffect extends ActiveMagicEffect
{Runs on each subdued character: hold them down, recover health, stand up.}

Actor Property PlayerRef Auto
Spell Property SubdueAbility Auto
Faction Property SubduedFaction Auto
Faction Property PrisonerFaction Auto
GlobalVariable Property RecoverPercent Auto
GlobalVariable Property RegenPerSecond Auto
HEI_SubduedQuest Property SubduedQuest Auto
; Skyrim's own wounded kneel. Change this to play a custom crawl animation.
string Property PoseStart = "BleedoutStart" Auto
string Property PoseEnd = "BleedoutStop" Auto

Actor Me
float MaxHealth
float LastHealth

Event OnEffectStart(Actor akTarget, Actor akCaster)
	Me = akTarget
	If !Me || Me.IsDead()
		Return
	EndIf
	; The faction rank remembers aggression, plus 10 if hostile to the player.
	If !Me.IsInFaction(SubduedFaction)
		int saved = Me.GetActorValue("Aggression") as int
		If Me.IsHostileToActor(PlayerRef)
			saved += 10
		EndIf
		Me.AddToFaction(SubduedFaction)
		Me.SetFactionRank(SubduedFaction, saved)
	EndIf
	Me.SetActorValue("Aggression", 0.0)
	Me.StopCombatAlarm()
	Me.StopCombat()
	SubduedQuest.Hold(Me)
	RefreshSpeed(Me)
	Debug.SendAnimationEvent(Me, PoseStart)

	LastHealth = Me.GetActorValue("Health")
	float percent = Me.GetActorValuePercentage("Health")
	If percent > 0.001
		MaxHealth = LastHealth / percent
	Else
		MaxHealth = 100.0
	EndIf
	RegisterForSingleUpdate(1.0)
EndEvent

Event OnUpdate()
	If !Me || Me.IsDead() || Me.IsInFaction(PrisonerFaction)
		Return
	EndIf
	If Me.IsInCombat()
		Me.StopCombat()
	EndIf

	; Top up so the total gain is the set rate, natural regeneration included.
	float step = MaxHealth * RegenPerSecond.GetValue() / 100.0
	float current = Me.GetActorValue("Health")
	float gained = current - LastHealth
	If gained < 0.0
		gained = 0.0
	EndIf
	If gained < step
		Me.RestoreActorValue("Health", step - gained)
	EndIf
	LastHealth = Me.GetActorValue("Health")

	If Me.GetActorValuePercentage("Health") >= RecoverPercent.GetValue()
		Me.RemoveSpell(SubdueAbility)
	Else
		RegisterForSingleUpdate(1.0)
	EndIf
EndEvent

Event OnEffectFinish(Actor akTarget, Actor akCaster)
	If !akTarget || akTarget.IsDead()
		Return
	EndIf
	; still has the ability: the area merely unloaded, so stay subdued
	If akTarget.HasSpell(SubdueAbility)
		Return
	EndIf
	SubduedQuest.LetGo(akTarget)
	RefreshSpeed(akTarget)
	If akTarget.IsInFaction(PrisonerFaction) || !akTarget.IsInFaction(SubduedFaction)
		Return
	EndIf
	int saved = akTarget.GetFactionRank(SubduedFaction)
	bool hostile = saved >= 10
	If hostile
		saved -= 10
	EndIf
	akTarget.RemoveFromFaction(SubduedFaction)
	Debug.SendAnimationEvent(akTarget, PoseEnd)
	akTarget.SetActorValue("Aggression", saved as float)
	akTarget.EvaluatePackage()
	If hostile && akTarget.Is3DLoaded() && akTarget.GetDistance(PlayerRef) < 3000.0
		akTarget.StartCombat(PlayerRef)
	EndIf
EndEvent

; Skyrim only applies a new SpeedMult once carry weight changes.
Function RefreshSpeed(Actor akTarget)
	akTarget.ModActorValue("CarryWeight", 0.1)
	akTarget.ModActorValue("CarryWeight", -0.1)
EndFunction
