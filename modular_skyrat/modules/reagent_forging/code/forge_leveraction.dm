/obj/item/gun/ballistic/shotgun/leveraction
	name = "\improper handcrafted revolver"
	desc = "A traditional-style lever-action shotgun. It's a pattern even older than the woodstock pump-actions typically supplied to security, but can be used to the same effectiveness, with a little dexterity..."
	icon = 'modular_skyrat/modules/reagent_forging/icons/obj/forge_items.dmi'
	icon_state = "leveraction_preview"
	icon_preview = 'modular_skyrat/modules/reagent_forging/icons/obj/forge_items.dmi'
	icon_state_preview = "leveraction_preview"
	bolt_wording = "lever"
	material_flags = MATERIAL_EFFECTS | MATERIAL_AFFECT_STATISTICS | MATERIAL_ADD_PREFIX
	sawoff_bonus_recoil = 0
	//just a little extra damage as a treat
	projectile_damage_multiplier = 1.2
	weapon_weight = WEAPON_MEDIUM //set medium so that onehanded firing is possible
	///below stats should match or exceed the murphy's
	throwforce = 14
	force = 8

	var/onehanded_rack_delay = 10 DECISECONDS
	var/onehanded_recoil_penalty = 0.4

	//variables to apply to the gun if it is sawn
	var/sawn_damage_mult_penalty = 0.2
	var/sawn_onehanded_rack_delay = 6 DECISECONDS

/obj/item/gun/ballistic/shotgun/leveraction/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/reagent_imbued/weapon, oil_effects = list(FORGE_EFFECT_FORCE = 4))
	AddComponent(/datum/component/forge_smithable, \
		FORGING_WEAPON_REFORGING_MAX_QUALITY, \
		TRUE, \
		FORGING_WEAPON_REFORGING_MAX_PERFECT_HITS, \
		FORGING_WEAPON_REFORGING_MAX_BAD_HITS, \
		FORGING_WEAPON_REFORGING_AVERAGE_WAIT, \
		perfection_effects = list(FORGE_EFFECT_FORCE = MAX_PERFECT_FORCE_BONUS))


/obj/item/gun/ballistic/shotgun/leveraction/do_sawoff()
	. = ..()
	projectile_damage_multiplier -= sawn_damage_mult_penalty
	onehanded_rack_delay = sawn_onehanded_rack_delay

/obj/item/gun/ballistic/shotgun/leveraction/rack(mob/user = null)
	. = ..()
	if(!isnull(user))
		var/obj/item/bodypart/other_hand = user.has_hand_for_held_index(user.get_inactive_hand_index())
		if(user.get_inactive_held_item() || !other_hand)
			playsound(src, 'sound/effects/magic/clockwork/fellowship_armory.ogg', 35, TRUE, frequency = 90000 - (active * 30000))
			SpinAnimation(onehanded_rack_delay, 1, clockwise = FALSE)
			apply_onehanded_rack_delay()

/obj/item/gun/ballistic/shotgun/leveraction/proc/apply_onehanded_rack_delay()
	recent_rack = world.time + onehanded_rack_delay

/obj/item/gun/ballistic/shotgun/leveraction/calculate_recoil(mob/living/user, recoil_amount)
	var/obj/item/bodypart/other_hand = user.has_hand_for_held_index(user.get_inactive_hand_index())
	if(user.get_inactive_held_item() || !other_hand)
		recoil_amount += onehanded_recoil_penalty
	. = ..()

/obj/item/gun/ballistic/shotgun/leveraction/change_material_strength(datum/material/material, mat_amount, multiplier, remove = FALSE)
	blacksmithing_change_material_strength(src, material, mat_amount, multiplier, remove)

	var/density = material.get_property(MATERIAL_DENSITY)
	var/hardness = material.get_property(MATERIAL_HARDNESS)
	var/flexibility = material.get_property(MATERIAL_FLEXIBILITY)
	var/inaccuracy_modifier = max(0, ((flexibility * 2) - (density + hardness)) * 40 )
	var/damage_modifier = min(0, ((density + hardness) - (flexibility * 2)) / 20)

	if(!remove)
		spread += inaccuracy_modifier
		projectile_damage_multiplier += damage_modifier
	else
		spread -= inaccuracy_modifier
		projectile_damage_multiplier -= damage_modifier

/obj/item/gun/ballistic/shotgun/leveraction/give_manufacturer_examine()
	return


/*
/obj/item/gun/ballistic/shotgun/leveraction/update_icon(updates)
	. = ..()
	if(sawn_off)
		icon_state = "leveraction_wood_sawnoff"
	else
		icon_state = "leveraction_wood"
		*/

/obj/item/gun/ballistic/shotgun/leveraction/update_overlays()
	. = ..()

	var/mutable_appearance/metal_appearance
	var/mutable_appearance/wood_appearance
	if(sawn_off)
		metal_appearance = mutable_appearance(icon, "leveraction_metal_sawnoff")
		wood_appearance = mutable_appearance(icon, "leveraction_wood_sawnoff")
	else
		metal_appearance = mutable_appearance(icon, "leveraction_metal")
		wood_appearance = mutable_appearance(icon, "leveraction_wood")

	metal_appearance.color = main_material.color
	. += metal_appearance
	. += wood_appearance
