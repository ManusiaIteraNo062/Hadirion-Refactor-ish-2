extends Resource
class_name CharacterTemplate
## A playable character's base numbers. One .tres file per character in
## res://data/characters/ - open it in the editor and change the numbers in the
## Inspector. Upgrade and equipment bonuses (GearLibrary) are added on top when
## the team is built; skills come from SkillLibrary.

@export var id: String = ""
@export var display_name: String = ""
@export var health: int = 100
@export var attack: int = 10
@export var capability: int = 10
@export var speed: int = 10
## The free "no upgrade" entry in GearLibrary.
@export var base_upgrade_id: String = ""
## Name of the Basic attack.
@export var basic_name: String = "Strike"
@export var color: Color = Color.WHITE

## --- Battle art (optional; with no Idle picture the stick figure is drawn) ---
## One picture per pose, same canvas size, transparent, feet at the bottom
## centre, drawn facing RIGHT. See ASSET_RULES.md.
@export_group("Battle art")
@export var idle_texture: Texture2D
@export var attack_texture: Texture2D
@export var alter_texture: Texture2D
@export var hurt_texture: Texture2D
## OR an animated sprite sheet (a SpriteFrames resource). It wins over the single pictures above.
## Animations: idle (required), attack, alter, hurt, defeat, jump, guard. See ASSET_RULES.md.
@export var sprite_frames: SpriteFrames
## Played on the target when this character's Basic attack hits.
@export var attack_vfx: PackedScene
## Played on this character while they use an Alteration.
@export var alter_vfx: PackedScene
## Played on this character when they Guard.
@export var guard_vfx: PackedScene
## Position in the party (0 = first).
@export var party_order: int = 0

## --- Alteration: the alteration itself, summoned in front of the character (optional) ---
## A see-through figure that appears in front of the caster every time they use an Alteration,
## plays its "cast" animation and fades away. See PANDUAN_ALTERATION.md.
@export_group("Alteration (alteration)")
## A SpriteFrames with the animations: cast (required) and idle (optional, plays while it fades in).
@export var alteration_frames: SpriteFrames
## Played at the alteration when it appears / when it fades away (scenes from res://scenes/vfx/).
@export var alteration_appear_vfx: PackedScene
@export var alteration_vanish_vfx: PackedScene
## Where it stands relative to the character: x = towards the enemies, y = down (screen pixels, base size).
@export var alteration_offset: Vector2 = Vector2(90, 0)
## Size relative to the character (1.0 = same pixel size).
@export var alteration_size: float = 1.0
## How see-through it is (1 = solid, 0 = invisible) and its tint.
@export_range(0.0, 1.0, 0.05) var alteration_alpha: float = 0.6
@export var alteration_tint: Color = Color(0.8, 0.9, 1.0, 1.0)
## The frame of "cast" (counting from 0) where the spell is released: the damage shows up then.
@export var alteration_impact_frame: int = 4
