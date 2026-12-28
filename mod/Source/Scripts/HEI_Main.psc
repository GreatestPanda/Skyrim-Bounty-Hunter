Scriptname HEI_Main extends Quest
{Handcuffs and Custody - scanning, cuffing, prisoners and hand-over.}

Actor Property PlayerRef Auto
MiscObject Property Cuffs Auto
Armor Property WristCuffs Auto
MiscObject Property Gold Auto
Perk Property ArrestPerk Auto
Spell Property ArrestPower Auto
Spell Property SubdueAbility Auto
Faction Property SubduedFaction Auto
Faction Property PrisonerFaction Auto
Quest Property ScanQuest Auto
GlobalVariable Property PrisonerCount Auto
GlobalVariable Property InnocentBounty Auto
GlobalVariable Property RewardBase Auto
GlobalVariable Property RewardPerLevel Auto
GlobalVariable Property SpellsCountAsWeapons Auto
GlobalVariable Property KillOnHandover Auto
GlobalVariable Property CaravanPrice Auto
GlobalVariable Property CaravanPerLevel Auto
GlobalVariable Property CaravanNamedMult Auto
FormList Property WantedFactions Auto
Message Property ChallengeMessage Auto
Container Property SatchelContainer Auto

Actor[] Prisoners
int[] Kind           ; 0 = outlaw nobody pays for, 1 = wanted, 2 = innocent
bool[] BountyOwed    ; crime committed, but no hold to charge it to yet
ObjectReference[] Satchels
bool SetupDone = false
bool Busy = false
float SinceTick = 0.0
float ChallengeCooldown = 0.0
Actor NearbyGuard

Event OnInit()
	RegisterForSingleUpdate(2.0)
EndEvent

Event OnUpdate()
	If !SetupDone
		If !PlayerRef.Is3DLoaded() || !Game.IsFightingControlsEnabled()
			RegisterForSingleUpdate(5.0)
			Return
		EndIf
		SetupDone = true
		Prisoners = new Actor[8]
		Kind = new int[8]
		BountyOwed = new bool[8]
		Satchels = new ObjectReference[8]
		PlayerRef.AddPerk(ArrestPerk)
		PlayerRef.AddSpell(ArrestPower, false)
		PlayerRef.AddItem(Cuffs, 5, true)
		Debug.Notification("Handcuffs & Custody is active. You have 5 handcuffs.")
	EndIf

	float delay = 1.5
	If PlayerRef.IsInCombat()
		delay = 0.3
	EndIf
	Scan()
	If ChallengeCooldown > 0.0
		ChallengeCooldown -= delay
	EndIf
	CheckForGuards()
	SinceTick += delay
	If SinceTick >= 1.5
		SinceTick = 0.0
		TendPrisoners()
	EndIf
	RegisterForSingleUpdate(delay)
EndEvent

; ---------------------------------------------------------------- subduing

; Restarting the scan quest makes the engine refill its aliases with nearby
; humanoids at or below the health threshold.
Function Scan()
	ScanQuest.Stop()
	int i = 0
	While !ScanQuest.IsStopped() && i < 20
		Utility.Wait(0.05)
		i += 1
	EndWhile
	NearbyGuard = None
	If !ScanQuest.Start()
		Return
	EndIf
	i = 0
	While i < 10
		Actor found = (ScanQuest.GetAlias(i) as ReferenceAlias).GetActorReference()
		If found && !found.IsDead() && !found.IsEssential() && !found.IsBleedingOut() && !found.HasSpell(SubdueAbility)
			found.AddSpell(SubdueAbility, false)
		EndIf
		i += 1
	EndWhile
	NearbyGuard = (ScanQuest.GetAlias(10) as ReferenceAlias).GetActorReference()
EndFunction

; ---------------------------------------------------------------- cuffing

bool Function IsUnarmed(Actor akTarget)
	If akTarget.GetEquippedWeapon(false) || akTarget.GetEquippedWeapon(true)
		Return false
	EndIf
	If SpellsCountAsWeapons.GetValue() >= 1.0 && akTarget.IsInCombat()
		Return akTarget.GetActorValue("Magicka") < 10.0
	EndIf
	Return true
EndFunction

; Bandits and Forsworn by default. Other mods can add factions to the list.
bool Function IsWanted(Actor akTarget)
	int i = WantedFactions.GetSize()
	While i > 0
		i -= 1
		If akTarget.IsInFaction(WantedFactions.GetAt(i) as Faction)
			Return true
		EndIf
	EndWhile
	Return false
EndFunction

; A hold citizen is always innocent, even if they are fighting back because
; you attacked them. Outlaws have no crime faction and are hostile.
bool Function IsInnocent(Actor akTarget)
	If IsWanted(akTarget)
		Return false
	EndIf
	If akTarget.GetCrimeFaction()
		Return true
	EndIf
	If akTarget.IsInFaction(SubduedFaction)
		Return akTarget.GetFactionRank(SubduedFaction) < 10
	EndIf
	Return !akTarget.IsHostileToActor(PlayerRef)
EndFunction

Function TryCuff(Actor akTarget)
	If Busy || !SetupDone || !akTarget
		Return
	EndIf
	If akTarget == PlayerRef || akTarget.IsDead() || akTarget.IsChild() || akTarget.IsPlayerTeammate() || akTarget.IsInFaction(PrisonerFaction)
		Return
	EndIf
	Busy = true
	DoCuff(akTarget)
	Busy = false
EndFunction

Function DoCuff(Actor akTarget)
	bool unarmed = IsUnarmed(akTarget)
	If !unarmed && !akTarget.IsInFaction(SubduedFaction)
		Debug.Notification("They are armed and still able to fight.")
		Return
	EndIf
	int slot = FreeSlot()
	If slot < 0
		Debug.Notification("You can't manage any more prisoners.")
		Return
	EndIf
	If PlayerRef.GetItemCount(Cuffs) < 1
		Debug.Notification("You have no handcuffs.")
		Return
	EndIf

	int chance = 100
	If !unarmed
		chance = 100 - Math.Floor(akTarget.GetActorValuePercentage("Health") * 100.0 + 0.5)
	EndIf
	PlayerRef.RemoveItem(Cuffs, 1, true)
	If Utility.RandomInt(1, 100) > chance
		Debug.Notification("The handcuffs break! (" + chance + "% chance)")
		Return
	EndIf
	TakePrisoner(akTarget, slot)
EndFunction

Function TakePrisoner(Actor akTarget, int slot)
	bool isInnocentTarget = IsInnocent(akTarget)
	bool isWantedTarget = IsWanted(akTarget)
	int saved
	If akTarget.IsInFaction(SubduedFaction)
		saved = akTarget.GetFactionRank(SubduedFaction)
	Else
		saved = akTarget.GetActorValue("Aggression") as int
	EndIf
	If saved >= 10
		saved -= 10
	EndIf

	Prisoners[slot] = akTarget
	Kind[slot] = 0
	If isInnocentTarget
		Kind[slot] = 2
	ElseIf isWantedTarget
		Kind[slot] = 1
	EndIf
	BountyOwed[slot] = false
	If isInnocentTarget
		Faction hold = akTarget.GetCrimeFaction()
		If hold
			ChargeBounty(hold)
		Else
			BountyOwed[slot] = true
			Debug.Notification("You have abducted an innocent. The guards will hear of it.")
		EndIf
	Else
		; stops guards and rivals attacking a prisoner who is in custody
		akTarget.RemoveFromAllFactions()
	EndIf

	; Joining the prisoner faction first tells the subdue effect not to
	; hand control back when it ends.
	akTarget.AddToFaction(PrisonerFaction)
	akTarget.SetFactionRank(PrisonerFaction, saved)
	akTarget.RemoveSpell(SubdueAbility)
	akTarget.RemoveFromFaction(SubduedFaction)
	akTarget.SetActorValue("Aggression", 0.0)
	akTarget.StopCombatAlarm()
	akTarget.StopCombat()
	akTarget.SetRestrained(true)

	Confiscate(akTarget, slot)
	Shackle(akTarget)

	UpdateCount()
	Debug.SendAnimationEvent(akTarget, "BleedoutStop")
	Utility.Wait(1.5)
	Follow(slot)
	If isWantedTarget
		Debug.Notification("Prisoner secured. Take them to a guard.")
	ElseIf !isInnocentTarget
		Debug.Notification("Prisoner secured, but there is no bounty on them.")
	EndIf
EndFunction

; Everything they carry goes into "<Name>'s Possessions" at their side.
Function Confiscate(Actor akTarget, int slot)
	float angle = akTarget.GetAngleZ()
	ObjectReference bag = akTarget.PlaceAtMe(SatchelContainer, 1, true, true)
	If !bag
		Return
	EndIf
	bag.MoveTo(akTarget, 60.0 * Math.Cos(angle), -60.0 * Math.Sin(angle), 0.0)
	bag.SetScale(0.35)
	bag.Enable()
	If SKSE.GetVersion() > 0
		bag.SetDisplayName(akTarget.GetDisplayName() + "'s Possessions", true)
	EndIf
	akTarget.RemoveAllItems(bag, false, true)
	Satchels[slot] = bag
EndFunction

Function Shackle(Actor akTarget)
	akTarget.AddItem(WristCuffs, 1, true)
	akTarget.EquipItem(WristCuffs, true, true)
EndFunction

Function ChargeBounty(Faction akHold)
	int amount = InnocentBounty.GetValue() as int
	If amount > 0
		akHold.ModCrimeGold(amount, false)
		Debug.Notification("Unlawful arrest! " + amount + " bounty added.")
	EndIf
EndFunction

; ---------------------------------------------------------------- escorting

Function Follow(int slot)
	Actor p = Prisoners[slot]
	If !p || p.IsDead()
		Return
	EndIf
	float side = 70.0
	If slot % 2 == 1
		side = -70.0
	EndIf
	Debug.SendAnimationEvent(p, "OffsetBoundStandingStart")
	p.KeepOffsetFromActor(PlayerRef, side, -160.0 - (slot / 2) * 110.0, 0.0, 0.0, 0.0, 0.0, 350.0, 90.0)
EndFunction

Function TendPrisoners()
	int i = 0
	While i < 8
		Actor p = Prisoners[i]
		If p
			If p.IsDead() || p.IsDisabled()
				p.ClearKeepOffsetFromActor()
				ClearSlot(i)
			ElseIf !Busy
				If p.IsInCombat()
					p.StopCombat()
				EndIf
				If !p.Is3DLoaded() || p.GetDistance(PlayerRef) > 2500.0
					; fell behind, or you used a door / fast travelled
					float angle = PlayerRef.GetAngleZ()
					p.MoveTo(PlayerRef, -140.0 * Math.Sin(angle), -140.0 * Math.Cos(angle), 10.0)
					p.SetRestrained(true)
					; the game re-issues default outfits when an NPC loads
					p.RemoveAllItems()
					Shackle(p)
					Follow(i)
				ElseIf p.GetDistance(PlayerRef) > 700.0
					Follow(i)
				EndIf
			EndIf
		EndIf
		i += 1
	EndWhile
EndFunction

; ---------------------------------------------------------------- hand-over

Function HandOver(Actor akGuard)
	If Busy || !SetupDone || !akGuard || akGuard.IsDead()
		Return
	EndIf
	Busy = true
	; innocents come first: refuse, and the guard is no longer trading
	If !HoldingInnocent() || Challenge(akGuard)
		SellWanted(akGuard)
	EndIf
	Busy = false
EndFunction

Function SellWanted(Actor akGuard)
	int sold = 0
	int unwanted = 0
	int reward = 0
	int i = 0
	While i < 8
		Actor p = Prisoners[i]
		If p && !p.IsDead() && p.GetDistance(akGuard) < 2000.0
			If Kind[i] == 1 && !p.IsEssential()
				reward += RewardBase.GetValue() as int + p.GetLevel() * (RewardPerLevel.GetValue() as int)
				Jail(i)
				sold += 1
			Else
				unwanted += 1
			EndIf
		EndIf
		i += 1
	EndWhile
	If reward > 0
		PlayerRef.AddItem(Gold, reward)
	EndIf
	If sold > 0
		Debug.Notification("Prisoners handed over: " + sold)
	EndIf
	If unwanted > 0
		Debug.Notification("No bounty, no payment. The guard won't take: " + unwanted)
	EndIf
EndFunction

; What a caravan pays for one person: a base price, more for each level,
; and a multiple for unique, named characters.
int Function CaravanValue(Actor akTarget)
	float value = CaravanPrice.GetValue() + akTarget.GetLevel() * CaravanPerLevel.GetValue()
	If akTarget.GetActorBase().IsUnique()
		value *= CaravanNamedMult.GetValue()
	EndIf
	Return value as int
EndFunction

; The Khajiit caravans ask no questions: anyone, bounty or not.
; Essential characters are refused, because removing them would break quests.
Function SellToCaravan(Actor akTrader)
	If Busy || !SetupDone || !akTrader || akTrader.IsDead()
		Return
	EndIf
	Busy = true
	int sold = 0
	int refused = 0
	int payment = 0
	int i = 0
	While i < 8
		Actor p = Prisoners[i]
		If p && !p.IsDead() && p.GetDistance(akTrader) < 2000.0
			If p.IsEssential()
				refused += 1
			Else
				payment += CaravanValue(p)
				Jail(i)
				sold += 1
			EndIf
		EndIf
		i += 1
	EndWhile
	If payment > 0
		PlayerRef.AddItem(Gold, payment)
	EndIf
	If sold > 0
		Debug.Notification("Prisoners sold to the caravan: " + sold + ", for " + payment + " gold")
	EndIf
	If refused > 0
		Debug.Notification("Too well known for the caravan to take: " + refused)
	EndIf
	If sold + refused == 0
		Debug.Notification("Your prisoners are too far away.")
	EndIf
	Busy = false
EndFunction

bool Function HoldingInnocent()
	int i = 0
	While i < 8
		If Prisoners[i] && Kind[i] == 2
			Return true
		EndIf
		i += 1
	EndWhile
	Return false
EndFunction

; A guard who sees you leading an innocent steps in without being asked.
Function CheckForGuards()
	If Busy || ChallengeCooldown > 0.0 || !NearbyGuard || PlayerRef.IsInCombat()
		Return
	EndIf
	If !HoldingInnocent()
		Return
	EndIf
	If NearbyGuard.IsDead() || NearbyGuard.GetDistance(PlayerRef) > 700.0 || !NearbyGuard.HasLOS(PlayerRef)
		Return
	EndIf
	Busy = true
	Challenge(NearbyGuard)
	Busy = false
EndFunction

; Returns true if the player let the innocents go, false if the guard attacks.
bool Function Challenge(Actor akGuard)
	Faction hold = akGuard.GetCrimeFaction()
	int i = 0
	While i < 8
		If Prisoners[i] && BountyOwed[i] && hold
			ChargeBounty(hold)
			BountyOwed[i] = false
		EndIf
		i += 1
	EndWhile

	If ChallengeMessage.Show() == 0
		i = 0
		While i < 8
			If Prisoners[i] && Kind[i] == 2
				SetFree(i)
			EndIf
			i += 1
		EndWhile
		Return true
	EndIf

	ChallengeCooldown = 60.0
	akGuard.SetPlayerResistingArrest()
	akGuard.SetAlert(true)
	akGuard.StartCombat(PlayerRef)
	Return false
EndFunction

Function Jail(int slot)
	Actor p = Prisoners[slot]
	bool wasInnocent = Kind[slot] == 2
	p.ClearKeepOffsetFromActor()
	ClearSlot(slot)
	PlayerRef.AddItem(Cuffs, 1, true)
	p.SetAlpha(0.0, true)
	Utility.Wait(1.0)
	; A silent off-screen death lets "kill the bandit leader" bounties and
	; dungeon-cleared checks complete.
	; Innocents sold to a caravan just vanish, with no death recorded.
	If !wasInnocent && KillOnHandover.GetValue() >= 1.0
		p.KillSilent()
	EndIf
	p.Disable(false)
EndFunction

Function Release(Actor akTarget)
	If Busy || !SetupDone || !akTarget
		Return
	EndIf
	Busy = true
	int i = 0
	While i < 8
		If Prisoners[i] == akTarget
			SetFree(i)
			Debug.Notification("You release your prisoner.")
			i = 8
		EndIf
		i += 1
	EndWhile
	Busy = false
EndFunction

Function SetFree(int slot)
	Actor p = Prisoners[slot]
	bool wasInnocent = Kind[slot] == 2
	ObjectReference bag = Satchels[slot]
	int saved = p.GetFactionRank(PrisonerFaction)
	ClearSlot(slot)
	p.ClearKeepOffsetFromActor()
	Debug.SendAnimationEvent(p, "OffsetStop")
	p.UnequipItem(WristCuffs, false, true)
	p.RemoveItem(WristCuffs, 1, true)
	If wasInnocent && bag
		; an innocent gets back whatever you left in the satchel
		bag.RemoveAllItems(p, false, true)
		bag.Disable()
		bag.Delete()
	EndIf
	PlayerRef.AddItem(Cuffs, 1, true)
	p.RemoveFromFaction(PrisonerFaction)
	; released outlaws stay docile, innocents go back to normal
	If wasInnocent && saved > 0
		p.SetActorValue("Aggression", saved as float)
	EndIf
	p.SetRestrained(false)
	p.EvaluatePackage()
EndFunction

; ---------------------------------------------------------------- slots

int Function FreeSlot()
	int i = 0
	While i < 8
		If !Prisoners[i]
			Return i
		EndIf
		i += 1
	EndWhile
	Return -1
EndFunction

Function ClearSlot(int slot)
	Prisoners[slot] = None
	Kind[slot] = 0
	BountyOwed[slot] = false
	Satchels[slot] = None
	UpdateCount()
EndFunction

Function UpdateCount()
	int n = 0
	int i = 0
	While i < 8
		If Prisoners[i]
			n += 1
		EndIf
		i += 1
	EndWhile
	PrisonerCount.SetValue(n as float)
EndFunction
