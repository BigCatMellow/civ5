"""Read-only check for the stock Brave New World UI patterns used in this plan."""
import argparse
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("game", type=Path, nargs="?",
                    default=Path(r"C:\Program Files (x86)\Steam\steamapps\common\Sid Meier's Civilization V"))
bnw = parser.parse_args().game / "Assets/DLC/Expansion2"
ui = bnw / "UI/InGame"
checks = {
    ui / "InGame.lua": ["InGameUIAddin", "LoadNewContext"],
    ui / "UnitFlagManager.lua": ["bShowInStrategicView", "GetCurrHitPoints", "GetMaxHitPoints",
                                "SerialEventUnitSetDamage.Add", "SerialEventUnitDestroyed.Add"],
    ui / "CityBannerManager.lua": ["svStrikeButton.Anchor:SetWorldPosition", "RunCombatSim.Add",
                                   "SerialEventCitySetDamage.Add", "IsCapitalConnectedToCity",
                                   "GetFoodTurnsLeft", "GetProductionTurnsLeft"],
    ui / "WorldView/UnitPanel.lua": ["MovesLeft()", "MOVE_DENOMINATOR", "SerialEventUnitInfoDirty.Add"],
    ui / "WorldView/EnemyUnitPanel.lua": ["IsInvisible("],
    ui / "WorldView/MiniMapPanel.lua": ["GetStrategicViewOverlays", "SetStrategicViewOverlay"],
    ui / "WorldView/WorldView.lua": ["CanRangeStrikeAt(", "Events.SerialEventHexHighlight("],
    ui / "PlotMouseoverInclude.lua": ["IsRoutePillaged("],
    bnw / "StrategicView/Civ5ArtDefines_SV_Expansion2_Inherited_Units.xml": ["ArtDefine_StrategicView"],
}
missing = 0
for file, terms in checks.items():
    lines = file.read_text(encoding="utf-8-sig", errors="replace").splitlines() if file.is_file() else []
    for term in terms:
        hit = next((i for i, line in enumerate(lines, 1)
                    if term in line and not line.lstrip().startswith("--")), None)
        print(f"{file.relative_to(bnw)}:{hit or 'MISSING'}  {term}")
        missing += hit is None
print(f"{sum(map(len, checks.values()))} source lookups, {missing} missing. No runtime behavior tested.")
raise SystemExit(int(bool(missing)))
