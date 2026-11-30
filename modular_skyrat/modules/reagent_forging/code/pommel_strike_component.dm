///Pommel Strike is a unique component used for various blacksmith items to give them knockdown alternate fires.
/datum/component/pommel_strike
	///the obj parent this component is attached to
	var/obj/obj_parent

	//vars for nonlethal strikes
	//time between nonlethal attacks
	var/strike_cooldown = 4 SECONDS
	COOLDOWN_DECLARE(nonlethal_strike_cooldown_timer)
	/// The path of the default sound to play when we stun something.
	var/on_stun_sound = 'sound/effects/woodhit.ogg'
	/// animation type to show when doing a nonlethal attack
	var/nonlethal_animation = ATTACK_ANIMATION_PIERCE
	//verbs to use when secondary attacking
	var/list/secondary_attack_verb_continuous = list("pommel strikes")
	var/list/secondary_attack_verb_simple = list("pommel strike")
	//below numbers are multiplied by the weapon's force
	//how much stamina damage to apply on a rightclick
	var/stamina_damage_multiplier
	//how long the victim should be knockdowned
	var/knockdown_time_multiplier = 0.5 DECISECONDS

/datum/component/pommel_strike/Initialize(strike_cooldown, knockdown_time_multiplier = 0.5 DECISECONDS, stamina_damage_multiplier = 2)
	if(!isobj(parent))
		return COMPONENT_INCOMPATIBLE

	obj_parent = parent
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(examine))
	RegisterSignal(parent, COMSIG_ITEM_ATTACK_SECONDARY, PROC_REF(try_pommelstrike))
	RegisterSignal(parent, COMSIG_ITEM_REQUESTING_CONTEXT_FOR_TARGET, PROC_REF(add_item_context))

/datum/component/pommel_strike/proc/examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_danger("The held side of the weapon can be used like a cudgel to knock people down.")

/datum/component/pommel_strike/proc/try_pommelstrike(mob/living/victim, mob/living/user, list/modifiers, list/attack_modifiers)
	SIGNAL_HANDLER
	if(!istype(target_mob))
		return

	COOLDOWN_START(src, nonlethal_strike_cooldown_timer, nonlethal_strike_cooldown)
	if(on_stun_sound)
		playsound(src, on_stun_sound, 30, TRUE, -1)
	if(try_baton_effect(target, user, modifiers, attack_modifiers))
		set_batoned(target, user, nonlethal_strike_cooldown)
		log_combat(user, target, "stunned", src.name)

/datum/component/pommel_strike/proc/try_baton_effect(mob/living/target, mob/living/user, list/modifiers, list/attack_modifiers)
	if(iscyborg(target))
		return FALSE

	var/trait_check = HAS_TRAIT(target, TRAIT_BATON_RESISTANCE)
	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		if(prob(70))
			human_target.force_say()

	var/stamina_damage = force * stamina_damage_multiplier
	var/knockdown_time = force * knockdown_time_multiplier
	var/armour_block = target.run_armor_check(BODY_ZONE_CHEST, MELEE, null, null, armour_penetration)

	target.apply_damage(stamina_damage, STAMINA, blocked = armour_block)
	if(!trait_check)
		target.Knockdown((isnull(stun_override) ? knockdown_time : stun_override))
	SET_ATTACK_FORCE(attack_modifiers, 0)
	MUTE_ATTACK_HITSOUND(attack_modifiers)
	HIDE_ATTACK_MESSAGES(attack_modifiers)
	SEND_SIGNAL(target, COMSIG_MOB_BATONED, user, src)
	return TRUE

/datum/component/pommel_strike/proc/add_item_context(obj/item/source, list/context, atom/target, mob/living/user)
	SIGNAL_HANDLER
	if (isturf(target))
		return NONE

	if(ishuman(target))
		context[SCREENTIP_CONTEXT_RMB] = "Non-lethally Attack"

	return CONTEXTUAL_SCREENTIP_SET
