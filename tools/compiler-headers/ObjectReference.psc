Scriptname ObjectReference extends Form Hidden
Function AddItem(Form akItemToAdd, int aiCount = 1, bool abSilent = false) native
Function RemoveItem(Form akItemToRemove, int aiCount = 1, bool abSilent = false, ObjectReference akOtherContainer = None) native
int Function GetItemCount(Form akItem) native
float Function GetDistance(ObjectReference akOther) native
float Function GetAngleZ() native
bool Function Is3DLoaded() native
bool Function IsDisabled() native
Function Disable(bool abFadeOut = false) native
Function MoveTo(ObjectReference akTarget, float afXOffset = 0.0, float afYOffset = 0.0, float afZOffset = 0.0, bool abMatchRotation = true) native
ObjectReference Function PlaceAtMe(Form akFormToPlace, int aiCount = 1, bool abForcePersist = false, bool abInitiallyDisabled = false) native
Function RemoveAllItems(ObjectReference akTransferTo = None, bool abKeepOwnership = false, bool abRemoveQuestItems = false) native
Function Enable(bool abFadeIn = false) native
Function Delete() native
Function SetScale(float afScale) native
bool Function SetDisplayName(string name, bool force = false) native
string Function GetDisplayName() native
int Function GetNumItems() native
Event OnActivate(ObjectReference akActionRef)
EndEvent
