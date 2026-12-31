/*
 * Fletched: hunters get their mana back quickly out of combat, like a pet its Focus.
 * Released under the GNU AGPL v3 license (see LICENSE).
 */

#include "ModFletched.h"
#include "Config.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "World.h"

#include <algorithm>

// Out of combat a hunter's mana bar fills at a fixed speed, the same at every level. The normal regeneration is part of that speed, not on top of it.
// In combat the speed is a setting of its own; at 0, the default, nothing changes there.

constexpr uint32 TICK_MS = 500;                 // short steps, so that the bar fills smoothly

static bool Fletched_Enable = true;
static float Fletched_Percent = 3.0f;           // of the full bar, each second
static float Fletched_CombatPercent = 0.0f;     // the same in combat

struct FletchedState : public DataMap::Base
{
    uint32 elapsed = 0;
    float rest = 0.0f;                          // less than one point of mana, kept for the next step (small bars at low level)
};

// what the core gives back by itself, see Player::Regenerate
static float NormalManaPerSecond(Player const* player)
{
    uint16 const field = player->IsUnderLastManaUseEffect() ? UNIT_FIELD_POWER_REGEN_INTERRUPTED_FLAT_MODIFIER : UNIT_FIELD_POWER_REGEN_FLAT_MODIFIER;
    return player->GetFloatValue(field + AsUnderlyingType(POWER_MANA)) * sWorld->getRate(RATE_POWER_MANA);
}

class FletchedWorld : public WorldScript
{
public:
    FletchedWorld() : WorldScript("FletchedWorld", { WORLDHOOK_ON_AFTER_CONFIG_LOAD }) {}

    void OnAfterConfigLoad(bool /*reload*/) override
    {
        Fletched_Enable = sConfigMgr->GetOption<bool>("Fletched.Enable", true);
        Fletched_Percent = std::clamp(sConfigMgr->GetOption<float>("Fletched.PercentPerSecond", 3.0f), 0.0f, 100.0f);
        Fletched_CombatPercent = std::clamp(sConfigMgr->GetOption<float>("Fletched.InCombat.PercentPerSecond", 0.0f), 0.0f, 100.0f);
    }
};

class FletchedPlayer : public PlayerScript
{
public:
    FletchedPlayer() : PlayerScript("FletchedPlayer", { PLAYERHOOK_ON_UPDATE }) {}

    void OnPlayerUpdate(Player* player, uint32 p_time) override
    {
        if (!Fletched_Enable || player->getClass() != CLASS_HUNTER)
            return;

        uint32 const full = player->GetMaxPower(POWER_MANA);
        float const percent = player->IsInCombat() ? Fletched_CombatPercent : Fletched_Percent;
        FletchedState* state = player->CustomData.GetDefault<FletchedState>("Fletched");
        if (!player->IsAlive() || percent <= 0.0f || player->GetPower(POWER_MANA) >= full)
        {
            state->elapsed = 0;
            state->rest = 0.0f;
            return;
        }

        state->elapsed += p_time;
        if (state->elapsed < TICK_MS)
            return;

        float const wanted = full * percent / 100.0f;
        float const missing = std::max(wanted - NormalManaPerSecond(player), 0.0f);
        float const gain = missing * state->elapsed / 1000.0f + state->rest;
        int32 const points = static_cast<int32>(gain);
        state->elapsed = 0;
        state->rest = gain - points;
        if (points > 0)
            player->ModifyPower(POWER_MANA, points);
    }
};

void AddFletchedScripts()
{
    new FletchedWorld();
    new FletchedPlayer();
}
