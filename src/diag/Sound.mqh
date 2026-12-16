// ABF Expert - sound toggle/state contract with no robot audio emulation (FR-060, D-04).
#ifndef ABF_SOUND_MQH
#define ABF_SOUND_MQH

#include "../core/Inputs.mqh"
#include "../core/State.mqh"

bool SoundToggleEnabled(const string symbol, const long account)
{
   return StateGetBool(StatePanelKey(symbol, account, "sound"), InpSoundOnSessions);
}

void SoundSetEnabled(const string symbol, const long account, const bool enabled)
{
   StateSetBool(StatePanelKey(symbol, account, "sound"), enabled);
}

long SoundButtonColor(const bool enabled)
{
   return enabled ? 7457838 : 4471351;
}

string SoundTooltip()
{
   return "Robot voice ON (green) / OFF (grey = silent)";
}

bool SoundEmulationShipped()
{
   return false; // D-04: audio assets unrecoverable/owner waived; trigger audit waived
}

#endif // ABF_SOUND_MQH
