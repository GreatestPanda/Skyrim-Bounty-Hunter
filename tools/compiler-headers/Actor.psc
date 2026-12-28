Scriptname Actor extends ObjectReference Hidden
Function AddPerk(Perk akPerk) native
bool Function AddSpell(Spell akSpell, bool abVerbose = true) native
bool Function RemoveSpell(Spell akSpell) native
bool Function HasSpell(Form akForm) native
Function AddToFaction(Faction akFaction) native
Function RemoveFromFaction(Faction akFaction) native
Function RemoveFromAllFactions() native
bool Function IsInFaction(Faction akFaction) native
int Function GetFactionRank(Faction akFaction) native
Function SetFactionRank(Faction akFaction, int aiRank) native
Faction Function GetCrimeFaction() native
float Function GetActorValue(string asValueName) native
float Function GetActorValuePercentage(string asValueName) native
Function SetActorValue(string asValueName, float afValue) native
Function RestoreActorValue(string asValueName, float afAmount) native
Weapon Function GetEquippedWeapon(bool abLeftHand = false) native
Function UnequipItem(Form akItem, bool abPreventEquip = false, bool abSilent = false) native
Function EquipItem(Form akItem, bool abPreventRemoval = false, bool abSilent = false) native
Function EvaluatePackage() native
int Function GetLevel() native
bool Function IsDead() native
bool Function IsInCombat() native
bool Function IsBleedingOut() native
bool Function IsChild() native
bool Function IsEssential() native
bool Function IsPlayerTeammate() native
bool Function IsHostileToActor(Actor akActor) native
Function KeepOffsetFromActor(Actor arTarget, float afOffsetX, float afOffsetY, float afOffsetZ, float afOffsetAngleX = 0.0, float afOffsetAngleY = 0.0, float afOffsetAngleZ = 0.0, float afCatchUpRadius = 20.0, float afFollowRadius = 5.0) native
Function ClearKeepOffsetFromActor() native
Function KillSilent(Actor akKiller = None) native
Function SetAlpha(float afTargetAlpha, bool abFade = false) native
Function SetRestrained(bool abRestrained = true) native
Function StartCombat(Actor akTarget) native
Function StopCombat() native
Function StopCombatAlarm() native
Function SetPlayerResistingArrest() native
Function SetAlert(bool abAlerted = true) native
bool Function HasLOS(ObjectReference akOther) native
Function ModActorValue(string asValueName, float afAmount) native
ActorBase Function GetActorBase() native
