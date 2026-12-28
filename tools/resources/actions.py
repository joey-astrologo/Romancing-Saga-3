"""Shared FE attack schema. Preserve bank-specific width and overloaded bytes."""
from ..cartridge import require
from .fixed import table


def action(row):
    row.columns("accuracy power")
    row.bits(scale=4,attempts=4)
    selector = row.value("parameter")
    row.value("damage_channels")
    row.bits(target_flag=1,same_side=1,side_mode=1,range_flags=2,group=1,target_flags=2)
    row.value("checks")
    row.bits(immunity=6,armor_bypass=1,immunity_high=1)
    if row.bits(flags=2,early=1,late=1,priority_flags=3,extra=1)&128:
        require(selector==255 or selector<48, "Extra effect outside FE:2D00")
    row.bits(rule_flags=3,lowest_hp=1,fallback=1,formation=1,class40=1,class80=1)
    row.value("effect")
    env = row.bits(environment_a=3,environment_b=3,field_flag=1,always=1)
    require(env&7<=3 and env>>3&7<=4, "Environment outside selector range")
    row.bits(proficiency=4,multiplier=4)
    row.bits(cost=5,jp=1,all_points=1,cost_flag=1)


def wide(row):
    action(row)
    row.value("evasion")
    row.value("reserved",maximum=0)


def extra(row):
    row.columns("class_bypass primary")
    row.bits(conceal=1,marker=1,subject_condition=1,other=5)
    row.columns("reductions reduction_amount boost")


def extract(image):
    yield from table(image,"5G","EnemyAttacks",0x3E1D00,256,16,wide,
                     "LocateAlternateAction","ReadActionParameters","TryEnemyTargetRules","TryBattleEvasion")
    yield from table(image,"5G","ActionExtras",0x3E2D00,48,6,extra,
                     "ApplyExtraFields","TestClassBypass","SelectActionPresentation")
