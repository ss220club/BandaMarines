//Procedures in this file: Opening and closing incisions. Clamping bleeds. Opening and closing ribcage/skull etc., proof of concept do-nothing non-human surgery.

//////////////////////////////////////////////////////////////////
// INCISION SURGERIES //
//////////////////////////////////////////////////////////////////

/datum/surgery/open_incision
	name = "Open Incision"
	priority = SURGERY_PRIORITY_MAXIMUM
	possible_locs = ALL_LIMBS
	invasiveness = list(SURGERY_DEPTH_SURFACE)
	required_surgery_skill = SKILL_SURGERY_NOVICE
	steps = list(
		/datum/surgery_step/incision,
		/datum/surgery_step/clamp_bleeders_step,
		/datum/surgery_step/cauterize/abort,
		/datum/surgery_step/suture_incision/abort,
		/datum/surgery_step/retract_skin,
	)
	lying_required = FALSE
	self_operable = TRUE
	pain_reduction_required = PAIN_REDUCTION_MEDIUM

//------------------------------------

/datum/surgery_step/incision
	name = "Make Incision"
	desc = "сделать разрез"
	tools = SURGERY_TOOLS_INCISION
	time = 2 SECONDS
	//preop_sound is handled in surgery_step/proc/use_custom_preop_sound in surgery_steps.dm
	//success_sound is handled uniquely in surgery_step/incision/success
	failure_sound = 'sound/surgery/organ2.ogg'

/datum/surgery_step/incision/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	if(tool_type == /obj/item/tool/surgery/scalpel/manager)
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете делать программный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает делать программный разрез на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает делать программный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("Вы чувствуете ужасно острую боль в [ru_name_affected_limb], когда раздвигается плоть!", 1) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете делать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает делать разрез на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает делать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("Вы чувствуете ужасно жгучую боль в [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION

	log_interact(user, target, "[key_name(user)] began making an incision in [key_name(target)]'s [surgery.affected_limb.display_name].")

/datum/surgery_step/incision/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/obj/item/tool/surgery/scalpel/laser/las_scalpel = tool
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION

	if(tool_type == /obj/item/tool/surgery/scalpel/manager)
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете делать программный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)] that is now bleeding."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать программный разрез на вашей [ru_name_affected_limb] that is now bleeding."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать программный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)] that is now bleeding.")) // SS220 EDIT ADDICTION
		playsound(get_turf(target), 'sound/surgery/retractor2.ogg', vol = 40, sound_range = 1)
		surgery.status += 6 //IMS completes all steps.
		surgery.affected_limb.surgery_status |= (INCISION_WIDENED | INCISION_CLAMPED)

	else if(tool_type == /obj/item/tool/surgery/scalpel/laser && prob(las_scalpel.bloodlessprob))
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете делать лазерный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."),
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать лазерный разрез на вашей [ru_name_affected_limb]."),
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать лазерный разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."))
		playsound(get_turf(target), 'sound/surgery/laserscalpel2.ogg', vol = 40, sound_range = 1) //good laser scalpels get the true success noise.
		surgery.status += 3 //A laser scalpel may cauterise as it cuts.
		surgery.affected_limb.surgery_status |= (INCISION_MADE | INCISION_CLAMPED)
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете делать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), //SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать разрез на вашей [ru_name_affected_limb]."), //SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает делать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) //SS220 EDIT ADDICTION
		playsound(get_turf(target), 'sound/surgery/scalpel2.ogg', vol = 40, sound_range = 1) //naughty laser scalpels get the normal scalpel sound if they fail to make bloodless incisions.

		if(!(surgery.affected_limb.status & LIMB_SYNTHSKIN))
			var/datum/effects/bleeding/external/incision_bleed = new(target, surgery.affected_limb, 10)
			incision_bleed.duration = 10 MINUTES //A weak bleed, but it doesn't stop on its own.
			surgery.affected_limb.bleeding_effects_list += incision_bleed
			surgery.affected_limb.surgery_status |= (INCISION_MADE | INCISION_BLEEDING)
		else
			surgery.status += 3 // synth skin doesn't cause bleeders
			surgery.affected_limb.surgery_status |= (INCISION_MADE | INCISION_CLAMPED)

	surgery.affected_limb.incision_int_bleeding_flag_check()
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_SHALLOW //Descriptionwise this is done by the retractor, but putting it here means people can examine to see if an unfinished surgery has been done.
	user.add_blood(target.get_blood_color(), BLOOD_HANDS)
	log_interact(user, target, "[key_name(user)] made an incision in [key_name(target)]'s [surgery.affected_limb.display_name], beginning [surgery].")

/datum/surgery_step/incision/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION

	switch(tool_type)
		if(/obj/item/tool/surgery/scalpel/manager)
			user.affected_message(target,
				SPAN_WARNING("Ваша рука дёргается, когда система искрит, проделывая ужасную дыру в [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, когда система искрит, проделывая ужасную дыру в вашей [ru_name_affected_limb]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, когда система искрит, проделывая ужасную дыру в [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) //SS220 EDIT ADDICTION

			target.apply_damage(15, BRUTE, target_zone)
			target.apply_damage(15, BURN, target_zone)
		if(/obj/item/tool/surgery/scalpel/laser)
			user.affected_message(target,
				SPAN_WARNING("Ваша рука дёргается, когда лазерный скальпель искрит, оставляя большой ожог на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, когда лазерный скальпель искрит, оставляя большой ожог на вашей [ru_name_affected_limb]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, когда лазерный скальпель искрит, оставляя большой ожог на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) //SS220 EDIT ADDICTION

			target.apply_damage(7.5, BRUTE, target_zone)
			target.apply_damage(12.5, BURN, target_zone)
		else
			user.affected_message(target,
				SPAN_WARNING("Ваша рука дёргается, оставляя большой разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, оставляя большой разрез на вашей [ru_name_affected_limb]!"), //SS220 EDIT ADDICTION
				SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, оставляя большой разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) //SS220 EDIT ADDICTION

			target.apply_damage(10, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] failed to make an incision in [key_name(target)]'s [surgery.affected_limb.display_name], aborting [surgery].")
	return FALSE

//------------------------------------

/datum/surgery/clamp_bleeders
	name = "Clamp Bleeders"
	priority = SURGERY_PRIORITY_HIGH
	possible_locs = ALL_LIMBS
	invasiveness = list(SURGERY_DEPTH_SHALLOW, SURGERY_DEPTH_DEEP)
	required_surgery_skill = SKILL_SURGERY_NOVICE
	steps = list(/datum/surgery_step/clamp_bleeders_step)
	lying_required = FALSE
	self_operable = TRUE
	pain_reduction_required = PAIN_REDUCTION_MEDIUM

/datum/surgery/clamp_bleeders/can_start(mob/user, mob/living/carbon/patient, obj/limb/patient_limb, obj/item/tool)
	for(var/datum/effects/bleeding/external/bleeding in patient_limb.bleeding_effects_list)
		return TRUE
	return FALSE
//------------------------------------

/datum/surgery_step/clamp_bleeders_step
	name = "Clamp Bleeders"
	desc = "остановить кровотечение"
	//Tools used to clamp bleeders by either clamping them shut or tying them shut. Fixovein is a substitute but also a real surgery tool.
	tools = SURGERY_TOOLS_PINCH

	///Tools used to stem bleeders by specifically tying them up. List used for specific messaging as there's two of these.
	var/ligation_tools = list(/obj/item/stack/cable_coil)
	time = 2 SECONDS
	preop_sound = 'sound/surgery/hemostat1.ogg'
	success_sound = 'sound/surgery/hemostat2.ogg'
	failure_sound = 'sound/surgery/organ1.ogg'

/datum/surgery_step/clamp_bleeders_step/skip_step_criteria(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return TRUE //This step is optional.

/datum/surgery_step/clamp_bleeders_step/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	if(tool_type in ligation_tools)
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете зашивать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зашивать кровеносные сосуды на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зашивать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете зажимать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зажимать кровеносные сосуды на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зажимать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	target.custom_pain("Вы чувствуете, как что-то пульсирует под вашей [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION
	log_interact(user, target, "[key_name(user)] began clamping bleeders in [key_name(target)]'s [surgery.affected_limb.display_name], possibly beginning [surgery].")

/datum/surgery_step/clamp_bleeders_step/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	if(tool_type in ligation_tools)
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете зашивать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], останавливая кровотечение от разреза."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать кровеносные сосуды на вашей [ru_name_affected_limb], останавливая кровотечение от разреза."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], останавливая кровотечение от разреза.")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете зажимать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зажимать кровеносные сосуды на вашей [ru_name_affected_limb]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зажимать кровеносные сосуды на [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION

	surgery.affected_limb.surgery_status |= INCISION_CLAMPED
	surgery.affected_limb.surgery_status &= ~INCISION_BLEEDING
	target.update_surgery_overlays()
	log_interact(user, target, "[key_name(user)] clamped bleeders in [key_name(target)]'s [surgery.affected_limb.display_name], possibly ending [surgery].")

	var/surface_modifier = target.buckled?.surgery_duration_multiplier
	if(!surface_modifier)
		surface_modifier = SURGERY_SURFACE_MULT_AWFUL
		for(var/obj/surface in get_turf(target))
			if(surface_modifier > surface.surgery_duration_multiplier)
				surface_modifier = surface.surgery_duration_multiplier


	if(surface_modifier == SURGERY_SURFACE_MULT_IDEAL)
		surgery.affected_limb.remove_all_bleeding(TRUE, FALSE)
		return

	var/bleeding_multiplier_bad_surface = surface_modifier - 1
	for(var/datum/effects/bleeding/external/external_bleed in surgery.affected_limb.bleeding_effects_list)
		external_bleed.blood_loss *= bleeding_multiplier_bad_surface
		to_chat(user, SPAN_WARNING("Остановка кровотечения займёт больше времени."))


/datum/surgery_step/clamp_bleeders_step/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	user.affected_message(target,
		SPAN_WARNING("Your hand slips and tears several blood vessels in [target]'s [surgery.affected_limb.display_name], causing internal bleeding! Blood gushes all over and fills the surgical site!"),
		SPAN_WARNING("[user]'s hand slips and tears several blood vessels in your [surgery.affected_limb.display_name], causing internal bleeding! Blood gushes all over and fills the surgical site!"),
		SPAN_WARNING("[user]'s hand slips and tears several blood vessels in [target]'s [surgery.affected_limb.display_name], causing internal bleeding! Blood gushes all over and fills the surgical site!"))

	target.custom_pain("You feel something rip in your [surgery.affected_limb.display_name]!", 1)
	if(target.stat == CONSCIOUS)
		to_chat(user, SPAN_WARNING("Blood is gushing out of your [surgery.affected_limb.display_name]! It looks horrifying!"))
		if(target.pain.reduction_pain < surgery.pain_reduction_required)//if patient is not under the proper anesthesia
			target.emote("pain")

	user.add_blood(target.get_blood_color(), BLOOD_HANDS) //messy
	user.add_blood(target.get_blood_color(), BLOOD_BODY) //splish splosh
	var/datum/wound/internal_bleeding/int_bleeding = new (0)
	surgery.affected_limb.add_bleeding(int_bleeding, TRUE)
	surgery.affected_limb.wounds += int_bleeding
	target.apply_damage(4, BRUTE, target_zone)
	surgery.affected_limb.incision_int_bleeding_flag_check()
	target.update_surgery_overlays()
	log_interact(user, target, "[key_name(user)] failed to clamp bleeders in [key_name(target)]'s [surgery.affected_limb.display_name], possibly ending [surgery].")
	return FALSE

//------------------------------------

/datum/surgery_step/retract_skin
	name = "Widen Incision"
	desc = "расширить разрез"
	time = 2 SECONDS
	//Tools used to pry open specifically incisions. Contains INCISION tools at lengthy delays, mainly so surgeons can dramatically slash open incisions with them.
	tools = SURGERY_TOOLS_PRY
	preop_sound = 'sound/surgery/retractor1.ogg'
	success_sound = 'sound/surgery/retractor2.ogg'
	failure_sound = 'sound/surgery/organ1.ogg'

/datum/surgery_step/retract_skin/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	if(target_zone == "groin")
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете оттягивать кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает оттягивать кожу и ткани вокруг разреза на нижней части вашего живота, используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает оттягивать кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете оттягивать кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает оттягивать кожу и ткани вокруг разреза на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает оттягивать кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	target.custom_pain("Вы чувствуете, как растягивается и натягивается кожа на вашей [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION
	log_interact(user, target, "[key_name(user)] began retracting skin in [key_name(target)]'s [surgery.affected_limb.display_name].")

/datum/surgery_step/retract_skin/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	// SS220 START EDIT ADDICTION
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name)
	var/h_his = target.ru_p_them()
	//switch(target.gender)
	//	if(MALE)
	//		h_his = "his"
	//	if(FEMALE)
	//		h_his = "her"
	//	if(PLURAL)
	//		h_his = "their"
	// SS220 END EDIT ADDICTION

	switch(target_zone)
		if("chest")
			user.affected_message(target,
				SPAN_NOTICE("Вы оттягиваете кожу и ткани вокруг разреза на груди [target.declent_ru(GENITIVE)], обнажая [h_his] грудную клетку."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на вашей груди, обнажая грудную клетку."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на груди [target.declent_ru(GENITIVE)], обнажая [h_his] грудную клетку.")) // SS220 EDIT ADDICTION
			surgery.affected_limb.surgery_status |= INCISION_BONE_CLOSED
		if("head")
			user.affected_message(target,
				SPAN_NOTICE("Вы оттягиваете кожу и ткани вокруг разреза на голове [target.declent_ru(GENITIVE)], обнажая [h_his] череп."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на вашей голове, обнажая череп."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на голове [target.declent_ru(GENITIVE)], обнажая [h_his] череп.")) // SS220 EDIT ADDICTION
			surgery.affected_limb.surgery_status |= INCISION_BONE_CLOSED

		if("groin")
			user.affected_message(target,
				SPAN_NOTICE("Вы оттягиваете кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], обнажая [h_his] внутренние органы."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на нижней части вашего живота, обнажая внутренние органы."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], обнажая [h_his] внутренние органы.")) // SS220 EDIT ADDICTION
			surgery.affected_limb.surgery_status |= INCISION_PELVIS_HIDDEN
		else
			user.affected_message(target,
				SPAN_NOTICE("Вы оттягиваете кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], exposing [h_his] bones and blood vessels."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на вашей [ru_name_affected_limb], exposing your bones and blood vessels."), // SS220 EDIT ADDICTION
				SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] оттягивает кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], exposing [h_his] bones and blood vessels.")) // SS220 EDIT ADDICTION

	surgery.affected_limb.surgery_status |= INCISION_WIDENED
	surgery.affected_limb.surgery_status &= ~INCISION_MADE
	target.update_surgery_overlays()
	log_interact(user, target, "[key_name(user)] retracted skin in [key_name(target)]'s [surgery.affected_limb.display_name], ending [surgery].")

/datum/surgery_step/retract_skin/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	// SS220 START EDIT ADDICTION
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	var/h_his = target.ru_p_them()
	//switch(target.gender)
	//	if(MALE)
	//		h_his = "his"
	//	if(FEMALE)
	//		h_his = "her"
	//	if(PLURAL)
	//		h_his = "their"
	// SS220 END EDIT ADDICTION

	switch(target_zone)
		if("head")
			user.affected_message(target,
				SPAN_WARNING("Вы разрываете кожу и ткани вокруг разреза на голове [target.declent_ru(GENITIVE)], обнажая [h_his] череп!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на вашей голове, обнажая череп!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на голове [target.declent_ru(GENITIVE)], обнажая [h_his] череп!")) // SS220 EDIT ADDICTION
			surgery.affected_limb.surgery_status |= INCISION_BONE_CLOSED

		if("groin")
			user.affected_message(target,
				SPAN_WARNING("Вы разрываете кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], обнажая [h_his] внутренние органы!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на нижней части вашего живота, обнажая внутренние органы!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на нижней части живота [target.declent_ru(GENITIVE)], обнажая [h_his] внутренние органы!")) // SS220 EDIT ADDICTION
			surgery.affected_limb.surgery_status |= INCISION_PELVIS_HIDDEN

		if("chest")
			user.affected_message(target,
				SPAN_WARNING("You tear open the incision on [target]'s [surgery.affected_limb.display_name] with \the [tool]!"),
				SPAN_WARNING("[user] tears the incision on your [surgery.affected_limb.display_name] open with \the [tool]!"),
				SPAN_WARNING("[user] tears the incision on [target]'s [surgery.affected_limb.display_name] open with \the [tool]!"))
			surgery.affected_limb.surgery_status |= INCISION_BONE_CLOSED
		else
			user.affected_message(target,
				SPAN_WARNING("Вы разрываете кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], раскрывая кровеносные сосуды!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на вашей [ru_name_affected_limb], раскрывая кровеносные сосуды!"), // SS220 EDIT ADDICTION
				SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрывает кожу и ткани вокруг разреза на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], раскрывая кровеносные сосуды!")) // SS220 EDIT ADDICTION

	if(target.stat == CONSCIOUS)
		if(target.pain.reduction_pain < surgery.pain_reduction_required) //if patient is not under the proper anesthesia
			target.emote("pain")

	surgery.affected_limb.surgery_status |= INCISION_WIDENED
	surgery.affected_limb.surgery_status &= ~INCISION_MADE
	surgery.affected_limb.incision_int_bleeding_flag_check()
	target.update_surgery_overlays()
	if(tool.hitsound)
		playsound(get_turf(target), tool.hitsound, 25, TRUE)
	target.apply_damage(15, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] violently retracted skin in [key_name(target)]'s [surgery.affected_limb.display_name], ending [surgery].")
	return TRUE //Failing to finish this step doesn't fail it, it just means you do it a lot more violently.

//------------------------------------

/datum/surgery/close_incision
	name = "Close Incision"
	priority = SURGERY_PRIORITY_MINIMUM
	possible_locs = ALL_LIMBS
	required_surgery_skill = SKILL_SURGERY_NOVICE
	steps = list(/datum/surgery_step/cauterize)
	lying_required = FALSE
	self_operable = TRUE
	pain_reduction_required = PAIN_REDUCTION_MEDIUM

//------------------------------------

/datum/surgery_step/cauterize
	name = "Cauterize Incision"
	desc = "прижечь разрез"
	tools = SURGERY_TOOLS_CAUTERIZE
	time = 2.5 SECONDS
	var/tools_lit = list(
		/obj/item/tool/lighter,
		/obj/item/clothing/mask/cigarette,
		/obj/item/tool/weldingtool,
		)
	//preop_sound is handled in surgery_step/proc/use_custom_preop_sound in surgery_steps.dm
	success_sound = 'sound/surgery/cautery2.ogg'
	failure_sound = 'sound/items/welder.ogg'

/datum/surgery_step/cauterize/tool_check(mob/user, obj/item/tool, datum/surgery/surgery)
	. = ..()
	if((. in tools_lit) && !tool.heat_source) //Light your damned tools.
		return FALSE

/datum/surgery_step/cauterize/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_NOTICE("Вы начинаете прижигать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает прижигать разрез на вашей [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает прижигать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	target.custom_pain("Вы чувствуете, как пригорает кожа на вашей [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION
	log_interact(user, target, "[key_name(user)] began cauterizing an incision in [key_name(target)]'s [surgery.affected_limb.display_name], beginning [surgery].")

/datum/surgery_step/cauterize/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_NOTICE("Вы завершаете прижигать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает прижигать разрез на вашей [ru_name_affected_limb]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает прижигать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION

	surgery.affected_limb.remove_surgery_flags()
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
	surgery.affected_limb.remove_all_bleeding(TRUE, FALSE)
	target.pain.recalculate_pain()

	log_interact(user, target, "[key_name(user)] cauterized an incision in [key_name(target)]'s [surgery.affected_limb.display_name], ending [surgery].")

/datum/surgery_step/cauterize/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_WARNING("Ваша рука дёргается, оставляя небольшой ожог на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
		SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, оставляя небольшой ожог на вашей [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
		SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, оставляя небольшой ожог на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION

	target.apply_damage(3, BURN, target_zone)
	log_interact(user, target, "[key_name(user)] failed to cauterize an incision in [key_name(target)]'s [surgery.affected_limb.display_name], aborting [surgery].")
	return FALSE

/datum/surgery_step/cauterize/abort
	name = "Abort Surgery"
	desc = "close the incision early"

/datum/surgery_step/cauterize/abort/skip_step_criteria(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return TRUE //If you opened the wrong limb or you need to close an autopsy incision; this has you covered. Different from amputation abortion.

/datum/surgery_step/cauterize/abort/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	user.affected_message(target,
		SPAN_NOTICE("You cauterize the incision on [target]'s [surgery.affected_limb.display_name]."),
		SPAN_NOTICE("[user] cauterizes the incision on your [surgery.affected_limb.display_name]."),
		SPAN_NOTICE("[user] cauterizes the incision on [target]'s [surgery.affected_limb.display_name]."))

	surgery.affected_limb.remove_surgery_flags()
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
	surgery.affected_limb.remove_all_bleeding(TRUE, FALSE)
	target.pain.recalculate_pain()
	complete(target, surgery)
	log_interact(user, target, "[key_name(user)] cauterized an incision in [key_name(target)]'s [surgery.affected_limb.display_name], ending [surgery].")

//////////////////////////////////////////////////////////////////
// BONE-OPENING SURGERIES //
//////////////////////////////////////////////////////////////////

/datum/surgery/open_encased
	name = "Open Bone"
	priority = SURGERY_PRIORITY_LOW
	possible_locs = list("chest","head")
	required_surgery_skill = SKILL_SURGERY_ASSISTANT
	steps = list(
		/datum/surgery_step/saw_encased,
		/datum/surgery_step/cauterize/abort, //fuck, forgot I don't have enough bone gel/rods
		/datum/surgery_step/suture_incision/abort, //ditto
		/datum/surgery_step/open_encased_step,
		/datum/surgery_step/mend_encased,
	)
	pain_reduction_required = PAIN_REDUCTION_HEAVY

//------------------------------------

/datum/surgery_step/saw_encased
	name = "Saw Bone"
	desc = "разрезать кость"
	/*Tools used to cut ribs/skull. Same tools as SEVER_BONE, but with sawing tools being better than chopping ones.
	You're trying to cut through, but keep it and what's behind it intact.*/
	tools = list(
		/obj/item/tool/surgery/circular_saw = SURGERY_TOOL_MULT_IDEAL,
		/obj/item/attachable/bayonet = SURGERY_TOOL_MULT_SUBOPTIMAL,
		/obj/item/weapon/twohanded/fireaxe = SURGERY_TOOL_MULT_SUBSTITUTE,
		/obj/item/weapon/sword/machete = SURGERY_TOOL_MULT_SUBSTITUTE,
		/obj/item/tool/hatchet = SURGERY_TOOL_MULT_BAD_SUBSTITUTE,
		/obj/item/tool/kitchen/knife/butcher = SURGERY_TOOL_MULT_BAD_SUBSTITUTE,
	)
	time = 4 SECONDS
	//preop_sound is handled in surgery_step/proc/use_custom_preop_sound in surgery_steps.dm
	success_sound = 'sound/surgery/hemostat2.ogg'
	failure_sound = 'sound/effects/bone_break4.ogg'


/datum/surgery_step/saw_encased/skip_step_criteria(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/limb/affecting = target.get_limb(check_zone(user.zone_selected))
	if(affecting.status & LIMB_BROKEN)
		return TRUE //Don't need the saw if it's already fractured.


/datum/surgery_step/saw_encased/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	if(surgery.affected_limb.name == "head")
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает отпиливать вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает отпиливать вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	target.custom_pain("You can feel every vibration and cut in your [surgery.affected_limb.display_name]! It feels terrible!", 1)

	if(surgery.affected_limb.status & LIMB_BROKEN)
		to_chat(user, SPAN_NOTICE("Кость уже сломана, поэтому вы можете просто извлечь её."))
	log_interact(user, target, "[key_name(user)] began cutting through [key_name(target)]'s [surgery.affected_limb.encased], attempting [surgery].")

/datum/surgery_step/saw_encased/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_NOTICE("Вы завершаете отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает отпиливать вашу [ru_name_affected_limb]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает отпиливать [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION

	log_interact(user, target, "[key_name(user)] cut through [key_name(target)]'s [surgery.affected_limb.encased], beginning [surgery].")

/datum/surgery_step/saw_encased/failure(mob/living/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(surgery.affected_limb.status & LIMB_BROKEN) //Can't shatter what is already broken.
		//var/affected_bone = surgery.affected_limb.name == "chest" ? "ribs" : "skull" // SS220 EDIT ADDICTION
		user.affected_message(target,
			SPAN_WARNING("Вы разрезаете сломанную [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрезает вашу сломанную [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] разрезает сломанную [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION
		if(target.stat == CONSCIOUS)
			if (target.pain.reduction_pain >= surgery.pain_reduction_required) //if patient is under the proper anesthesia
				target.emote("pain") //BRO!?
			else
				target.emote("scream") //MY! ARRRRRRMMMM! - Scout from Team Fortress 2

	else
		user.affected_message(target,
			SPAN_WARNING("Вы ломаете [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] ломает вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("[capitalize(user.declent_ru(NOMINATIVE))] ломает [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION

		if(target.stat == CONSCIOUS)
			if (target.pain.reduction_pain >= surgery.pain_reduction_required) //if patient is under the proper anesthesia
				target.emote("pain") //HEY!!!
			else
				target.emote("scream") //MY! ARRRRRRMMMM! - Scout from Team Fortress 2
		surgery.affected_limb.fracture(100)

	target.update_surgery_overlays()
	user.animation_attack_on(target)
	if(tool.hitsound)
		playsound(get_turf(target), tool.hitsound, 25, TRUE)
	target.apply_damage(20, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] violently cut through [key_name(target)]'s [surgery.affected_limb.encased], beginning [surgery].")
	return TRUE

//------------------------------------

//This step can be skipped, and ends the surgery when completed. In rib-opening surgery, it can be skipped to abort the operation.
//In rib-closing surgery, it can be skipped to finish closing the ribcage, or completed to abort the operation.
/datum/surgery_step/open_encased_step
	name = "Pry Bones Open"
	desc = "раздвинуть распиленные кости"
	tools = SURGERY_TOOLS_PRY_ENCASED
	time = 2 SECONDS
	preop_sound = 'sound/surgery/retractor1.ogg'
	success_sound = 'sound/surgery/retractor2.ogg'
	failure_sound = 'sound/effects/bone_break4.ogg'

/datum/surgery_step/open_encased_step/skip_step_criteria(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return TRUE

/datum/surgery_step/open_encased_step/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	if(surgery.affected_limb.name == "head")
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете вынимать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вынимать вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вынимать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION
		target.custom_pain("Your [surgery.affected_limb.encased] still hurts so much from being sawed through, you don't notice [user] moving your bone flap away.", 1) //You're lifting a bone flap, not prying the skull open like you would with ribs.

	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете вынимать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вынимать вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вынимать [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("It feels as if your [surgery.affected_limb.display_name] is being split in two!", 1)
	log_interact(user, target, "[key_name(user)] began opening [key_name(target)]'s [surgery.affected_limb.encased], possibly beginning [surgery].")

/datum/surgery_step/open_encased_step/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	if(surgery.affected_limb.name == "head")
		user.affected_message(target,
			SPAN_NOTICE("You use [tool] to finish moving the bone flap on [target]'s [surgery.affected_limb.encased], exposing \his brain."),
			SPAN_NOTICE("[user] uses [tool] to finish moving the bone flap on your [surgery.affected_limb.encased], exposing your brain."),
			SPAN_NOTICE("[user] uses [tool] to moving the bone flap on [target]'s [surgery.affected_limb.encased], exposing \his brain."))

	else if(prob(10) && surgery.affected_limb.name == "chest") //RNG break chance for chest only, since you're only nudging a bone cap from the skull.
		user.affected_message(target,
			SPAN_NOTICE("[target]'s [surgery.affected_limb.encased] couldn't take the strain and fractured as you exposed \his vital organs with [tool]!"),
			SPAN_NOTICE("Your [surgery.affected_limb.encased] couldn't take the strain and fractured as [user] exposed your vital organs with [tool]!"),
			SPAN_NOTICE("[target]'s [surgery.affected_limb.encased] couldn't take the strain and fractured as [user] exposed \his vital organs with [tool]!"))

		surgery.affected_limb.fracture(100)
		if(target.stat == CONSCIOUS)
			if(target.pain.reduction_pain < surgery.pain_reduction_required) //if patient is not under the proper anesthesia. Patient under anesthesia can't feel shit.
				target.emote("scream") //AWWW FUCK MY RIBS!
	else
		user.affected_message(target,
			SPAN_NOTICE("You use [tool] to hold [target]'s [surgery.affected_limb.encased] open, exposing \his vital organs."),
			SPAN_NOTICE("[user] uses [tool] to hold your [surgery.affected_limb.encased] open, exposing your vital organs."),
			SPAN_NOTICE("[user] uses [tool] to hold [target]'s [surgery.affected_limb.encased] open, exposing \his vital organs."))

	surgery.affected_limb.surgery_status &= ~INCISION_BONE_CLOSED
	surgery.affected_limb.surgery_status |= INCISION_BONE_OPENED
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_DEEP
	complete(target, surgery) //This finishes the surgery.
	log_interact(user, target, "[key_name(user)] opened [key_name(target)]'s [surgery.affected_limb.encased], ending [surgery].")

/datum/surgery_step/open_encased_step/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(surgery.affected_limb.status & LIMB_BROKEN)
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION

		if(target.stat == CONSCIOUS)
			if (target.pain.reduction_pain >= surgery.pain_reduction_required) //if patient is under the proper anesthesia
				target.emote("pain") //Shit doc, watch it!
			else
				target.emote("scream") //MAN WHAT THE HELL!?
		surgery.affected_limb.fracture(100)

	target.update_surgery_overlays()
	target.apply_damage(15, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] failed to open [key_name(target)]'s [surgery.affected_limb.encased].")

//------------------------------------
/datum/surgery/open_encased/groin
	name = "Move Organs Away"
	possible_locs = list("groin")
	steps = list(
		/datum/surgery_step/open_encased_step/groin,
		/datum/surgery_step/clamp_bleeders_step,
	)
/datum/surgery/open_encased/groin/can_start(mob/user, mob/living/carbon/human/patient, obj/limb/patient_limb, obj/item/tool)
	return patient_limb.status & LIMB_BROKEN

/datum/surgery_step/open_encased_step/groin
	name = "Move Organs Away"
	desc = "move organs away from the pelvis"
	failure_sound = 'sound/surgery/organ1.ogg'

/datum/surgery_step/open_encased_step/groin/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type = issynth(target) ? "hydraulic systems" : "internal organs"

	user.affected_message(target,
		SPAN_NOTICE("You begin to gently move [target]'s [internals_type] away from \his [surgery.affected_limb.cavity] with [tool]."),
		SPAN_NOTICE("[user] begins to gently move your [internals_type] away from your [surgery.affected_limb.cavity] with [tool]."),
		SPAN_NOTICE("[user] begins to gently move [target]'s [internals_type] away from \his [surgery.affected_limb.cavity] open with [tool]."))

	target.custom_pain("The pressure of your [internals_type] moving around in your lower abdomen is excruciating!", 1)
	log_interact(user, target, "[key_name(user)] began moving organs in [key_name(target)]'s [surgery.affected_limb.cavity], possibly beginning [surgery].")

/datum/surgery_step/open_encased_step/groin/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type = issynth(target) ? "hydraulic systems" : "internal organs"
	var/h_his = "their" //[tool] doesn't have a gender.
	switch(target.gender)
		if(MALE)
			h_his = "his"
		if(FEMALE)
			h_his = "her"
		if(PLURAL)
			h_his = "their"

	user.affected_message(target,
		SPAN_NOTICE("You hold [target]'s [internals_type] away from \his [surgery.affected_limb.cavity] with [tool], exposing [h_his] pelvic bones."),
		SPAN_NOTICE("[user] holds your [internals_type] away from [surgery.affected_limb.cavity] with [tool], exposing your pelvic bones."),
		SPAN_NOTICE("[user] holds [target]'s [internals_type] away from \his [surgery.affected_limb.cavity] with [tool], exposing [h_his] pelvic bones."))

	surgery.affected_limb.surgery_status &= ~INCISION_PELVIS_HIDDEN
	surgery.affected_limb.surgery_status |= INCISION_PELVIS_EXPOSED
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_DEEP
	complete(target, surgery) //This finishes the surgery.
	log_interact(user, target, "[key_name(user)] moved organs away from [key_name(target)]'s [surgery.affected_limb.cavity], ending [surgery].")

/datum/surgery_step/open_encased_step/groin/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type = issynth(target) ? "hydraulic systems" : "internal organs"
	user.affected_message(target,
		SPAN_WARNING("Your hand slips, bruising [target]'s [internals_type] and contaminating \his lower abdomen!"),
		SPAN_WARNING("[user]'s hand slips, bruising your [internals_type] and contaminating your lower abdomen!"),
		SPAN_WARNING("[user]'s hand slips, bruising [target]'s [internals_type] and contaminating \his lower abdomen!"))

	if(target.stat == CONSCIOUS)
		if(target.pain.reduction_pain < surgery.pain_reduction_required)
			target.emote("pain")

	var/dam_amt = 3
	target.apply_damage(10, TOX)
	target.apply_damage(5, BRUTE, target_zone)

	for(var/datum/internal_organ/int_organ as anything in surgery.affected_limb.internal_organs)
		if(int_organ && int_organ.damage > 0)
			int_organ.take_damage(dam_amt,0)
			target.update_surgery_overlays()

	target.update_surgery_overlays()
	log_interact(user, target, "[key_name(user)] failed to move [key_name(target)]'s [internals_type] away from the [surgery.affected_limb.cavity].")

//------------------------------------

/datum/surgery/close_encased
	name = "Close Bone"
	priority = SURGERY_PRIORITY_MINIMUM
	possible_locs = list("chest","head")
	invasiveness = list(SURGERY_DEPTH_DEEP)
	required_surgery_skill = SKILL_SURGERY_ASSISTANT
	steps = list(
		/datum/surgery_step/close_encased_step,
		/datum/surgery_step/clamp_bleeders_step, //eh, why not
		/datum/surgery_step/open_encased_step,
		/datum/surgery_step/mend_encased,
	)
	pain_reduction_required = PAIN_REDUCTION_HEAVY

//------------------------------------

/datum/surgery_step/close_encased_step
	name = "Close Bone"
	desc = "вправить кости"
	tools = SURGERY_TOOLS_PRY_ENCASED
	time = 2 SECONDS
	preop_sound = 'sound/surgery/retractor1.ogg'
	success_sound = 'sound/surgery/retractor2.ogg'
	failure_sound = 'sound/effects/bone_break7.ogg'

/datum/surgery_step/close_encased_step/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(surgery.affected_limb.name == "head")
		user.affected_message(target,
			SPAN_NOTICE("You gently move [target]'s bone flap back into place on \his [surgery.affected_limb.encased] with [tool]."),
			SPAN_NOTICE("[user] gently moves your bone flap back into place on your [surgery.affected_limb.encased] with [tool]."),
			SPAN_NOTICE("[user] gently moves [target]'s bone flap back into place on \his [surgery.affected_limb.encased] with [tool]."))
		target.custom_pain("This... Actually does not hurt. Instead, it feels like your skull is a living puzzle being pieced together.", 1)

	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете вправлять [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вправлять вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает вправлять [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("You feel a crushing pressure in your [surgery.affected_limb.display_name]!", 1)
	log_interact(user, target, "[key_name(user)] began closing [key_name(target)]'s [surgery.affected_limb.encased], attempting to begin [surgery].")

/datum/surgery_step/close_encased_step/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_NOTICE("Вы вправляете [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] вправляет вашу [ru_name_affected_limb]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] вправляет [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION

	surgery.affected_limb.surgery_status &= ~INCISION_BONE_OPENED
	surgery.affected_limb.surgery_status |= INCISION_BONE_CLOSED
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_SHALLOW
	log_interact(user, target, "[key_name(user)] closed [key_name(target)]'s [surgery.affected_limb.encased], beginning [surgery].")

/datum/surgery_step/close_encased_step/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(surgery.affected_limb.status & LIMB_BROKEN)
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION

		if(target.stat == CONSCIOUS)
			if (target.pain.reduction_pain >= surgery.pain_reduction_required) //if patient is under the proper anesthesia
				target.emote("pain") //Shit doc, watch it!
			else
				target.emote("scream") //MAN WHAT THE HELL!?
		surgery.affected_limb.fracture(100)

	target.update_surgery_overlays()
	target.apply_damage(15, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] failed to close [key_name(target)]'s [surgery.affected_limb.encased], aborting [surgery].")

//------------------------------------

/datum/surgery/close_encased/groin
	name = "Move Organs Back"
	possible_locs = list("groin")
	steps = list(
		/datum/surgery_step/close_encased_step/groin,
		/datum/surgery_step/clamp_bleeders_step,
	)

//Gotta move dem organs back in place before closing the patient!
/datum/surgery_step/close_encased_step/groin
	name = "Move Organs Back"
	desc = "move the abdominopelvic organs back into place"
	failure_sound = 'sound/surgery/organ1.ogg'

/datum/surgery_step/close_encased_step/groin/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type
	if(issynth(target))
		internals_type = "hydraulic systems"
	else
		internals_type = "internal organs"

	user.affected_message(target,
		SPAN_NOTICE("You begin to gently move [target]'s [internals_type] in \his [surgery.affected_limb.cavity] back into place with [tool]."),
		SPAN_NOTICE("[user] begins to gently move your [internals_type] in your [surgery.affected_limb.cavity] back into place with [tool]."),
		SPAN_NOTICE("[user] begins to gently move [target]'s [internals_type] in \his [surgery.affected_limb.cavity] back into place with [tool]."))

	target.custom_pain("You feel a crushing pressure in your [surgery.affected_limb.display_name]!", 1)
	log_interact(user, target, "[key_name(user)] began moving [internals_type] back into place in [key_name(target)]'s [surgery.affected_limb.cavity], attempting to begin [surgery].")

/datum/surgery_step/close_encased_step/groin/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type
	if(issynth(target))
		internals_type = "hydraulic systems"
	else
		internals_type = "internal organs"

	user.affected_message(target,
		SPAN_NOTICE("You move [target]'s [internals_type] in \his [surgery.affected_limb.encased] back into place."),
		SPAN_NOTICE("[user] moves your [internals_type] in your [surgery.affected_limb.cavity] back into place."),
		SPAN_NOTICE("[user] moves [target]'s [internals_type] in \his [surgery.affected_limb.cavity] back into place."))

	surgery.affected_limb.surgery_status &= ~INCISION_PELVIS_EXPOSED
	surgery.affected_limb.surgery_status |= INCISION_PELVIS_HIDDEN
	target.update_surgery_overlays()
	target.incision_depths[target_zone] = SURGERY_DEPTH_SHALLOW
	complete(target, surgery) //This finishes the surgery.
	log_interact(user, target, "[key_name(user)] moved [internals_type] back in place into [key_name(target)]'s [surgery.affected_limb.cavity], beginning [surgery].")

/datum/surgery_step/close_encased_step/groin/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/internals_type
	if(issynth(target))
		internals_type = "hydraulic systems"
	else
		internals_type = "internal organs"

	user.affected_message(target,
		SPAN_WARNING("Your hand slips, bruising [target]'s [internals_type] and contaminating \his [surgery.affected_limb.cavity]!"),
		SPAN_WARNING("[user]'s hand slips, bruising your [internals_type] and contaminating your [surgery.affected_limb.cavity]!"),
		SPAN_WARNING("[user]'s hand slips, bruising [target]'s [internals_type] and contaminating \his [surgery.affected_limb.cavity]!"))

	if(target.stat == CONSCIOUS)
		if(target.pain.reduction_pain < surgery.pain_reduction_required)
			target.emote("pain")

	var/dam_amt = 3
	target.apply_damage(10, TOX)
	target.apply_damage(5, BRUTE, target_zone)

	for(var/datum/internal_organ/int_organ as anything in surgery.affected_limb.internal_organs)
		if(int_organ && int_organ.damage > 0)
			int_organ.take_damage(dam_amt,0)
			target.update_surgery_overlays()

	target.update_surgery_overlays()
	target.apply_damage(15, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] failed to move organs back in place into [key_name(target)]'s [surgery.affected_limb.cavity], aborting [surgery].")

/datum/surgery_step/mend_encased
	name = "Mend Bone"
	desc = "восстановить поврежденные кости"
	tools = SURGERY_TOOLS_BONE_MEND
	time = 3 SECONDS
	//preop_sound is handled in surgery_step/proc/use_custom_preop_sound in surgery_steps.dm
	//success_sound is handled in surgery_step/proc/use_custom_success_sound in surgery_steps.dm
	failure_sound = 'sound/surgery/organ2.ogg'

//Use materials to mend bones, same as /datum/surgery_step/mend_bones
/datum/surgery_step/mend_encased/extra_checks(mob/living/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery, repeating, skipped)
	. = ..()
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	if(istype(tool, /obj/item/tool/surgery/bonegel)) //If bone gel, use some of the gel
		var/obj/item/tool/surgery/bonegel/gel = tool
		if(!gel.use_gel(gel.mend_bones_fix_cost))
			to_chat(user, SPAN_BOLDWARNING("Внутри [tool.declent_ru(GENITIVE)] пусто!")) // SS220 EDIT ADDICTION
			return FALSE

	else //Otherwise, use metal rods
		var/obj/item/stack/rods/rods = user.get_inactive_hand()
		if(!istype(rods))
			to_chat(user, SPAN_BOLDWARNING("У вас должны быть металлические прутья, чтобы починить [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION
			return FALSE
		if(!rods.use(2)) //Refunded on failure
			to_chat(user, SPAN_BOLDWARNING("У вас должно быть больше металлических прутьев, чтобы починить [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION
			return FALSE

/datum/surgery_step/mend_encased/preop(mob/user, mob/living/carbon/target, surgery_step, step, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(tool_type == /obj/item/tool/surgery/bonegel)
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете лечить [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает лечить вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает лечить [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("Вы чувствуете, как что-то холодное и желеобразное жжёт внутри вашей [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы начинаете устанавливать металлическую пластину на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает устанавливать металлическую пластину на вашу [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает устанавливать металлическую пластину на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

		target.custom_pain("Вы чувствуете, как что-то закручивается внутрь вашей [ru_name_affected_limb]!", 1) // SS220 EDIT ADDICTION

	log_interact(user, target, "[key_name(user)] began mending [key_name(target)]'s [surgery.affected_limb.encased].")

/datum/surgery_step/mend_encased/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(tool_type == /obj/item/tool/surgery/bonegel)
		user.affected_message(target,
			SPAN_NOTICE("Вы вылечили [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] вылечил вашу [ru_name_affected_limb]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] вылечил [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION
	else
		var/improvised_desc = pick("древний хирург", "палач СПН", "сумасшедший цирюльник")
		user.affected_message(target,
			SPAN_NOTICE("Вы наспех укрепляете кости [ru_name_affected_limb] [target.declent_ru(GENITIVE)], словно какой-то [improvised_desc]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] наспех укрепляет кости вашей [ru_name_affected_limb], словно какой-то [improvised_desc]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] наспех укрепляет кости [ru_name_affected_limb] [target.declent_ru(GENITIVE)], словно какой-то [improvised_desc].")) // SS220 EDIT ADDICTION

	if(surgery.affected_limb.status & LIMB_BROKEN)
		to_chat(user, SPAN_NOTICE("Вы вылечили повреждения, нанесённые при извлечении органов, однако кость всё ещё сломана."))
	log_interact(user, target, "[key_name(user)] mended [key_name(target)]'s [surgery.affected_limb.encased], ending [surgery].")

/datum/surgery_step/mend_encased/failure(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.encased, ACCUSATIVE, surgery.affected_limb.encased) // SS220 EDIT ADDICTION
	if(surgery.affected_limb.status & LIMB_BROKEN)
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ещё больше повреждая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION
	else
		user.affected_message(target,
			SPAN_WARNING("Ваша рука дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая вашу [ru_name_affected_limb]!"), // SS220 EDIT ADDICTION
			SPAN_WARNING("Рука [user.declent_ru(GENITIVE)] дёргается, ломая [ru_name_affected_limb] [target.declent_ru(GENITIVE)]!")) // SS220 EDIT ADDICTION

		if(target.stat == CONSCIOUS)
			if (target.pain.reduction_pain >= surgery.pain_reduction_required) //if patient is under the proper anesthesia
				target.emote("pain") //Shit doc, watch it!
			else
				target.emote("scream") //MAN WHAT THE HELL!?
		surgery.affected_limb.fracture(100)
	target.update_surgery_overlays()
	target.apply_damage(10, BRUTE, target_zone)
	log_interact(user, target, "[key_name(user)] failed to mend [key_name(target)]'s [surgery.affected_limb.encased].")

	if(tool_type != /obj/item/tool/surgery/bonegel)
		to_chat(user, SPAN_NOTICE("Металлические прутья, использованные на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], отваливаются.")) // SS220 EDIT ADDICTION
		var/obj/item/stack/rods/rods = new /obj/item/stack/rods(get_turf(target))
		rods.amount = 2 //Refund 2 rods on failure
		rods.update_icon()
