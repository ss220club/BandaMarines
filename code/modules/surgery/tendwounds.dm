//For closing an open incision first.
/datum/surgery/suture_incision
	name = "Suture Incision"
	possible_locs = ALL_LIMBS
	invasiveness = list(SURGERY_DEPTH_SHALLOW)
	required_surgery_skill = SKILL_SURGERY_NOVICE
	pain_reduction_required = PAIN_REDUCTION_MEDIUM
	steps = list(/datum/surgery_step/suture_incision)
	lying_required = FALSE
	self_operable = TRUE

//------------------------------------

/datum/surgery_step/suture_incision
	name = "Suture Incision"
	desc = "зашить разрез"
	tools = SURGERY_TOOLS_SUTURE
	//Suturing incisions closed is distinctly faster than cauterise-swaphand-suture, but slower than cautery alone, meaning it's only better if wanting to both close and suture the incision.
	time = 3.5 SECONDS
	//preop_sound is handled in surgery_step/proc/use_custom_preop_sound in surgery_steps.dm
	//success_sound is handled in surgery_step/proc/use_custom_success_sound in surgery_steps.dm
	failure_sound = 'sound/surgery/retractor1.ogg'

/datum/surgery_step/suture_incision/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	user.affected_message(target,
		SPAN_NOTICE("Вы начинаете зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зашивать разрез на [ru_name_affected_limb], используя [tool.declent_ru(ACCUSATIVE)]."), // SS220 EDIT ADDICTION
		SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] начинает зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], используя [tool.declent_ru(ACCUSATIVE)].")) // SS220 EDIT ADDICTION

	target.custom_pain("Вы чувствуете, как игла прокалывает вашу плоть на [ru_name_affected_limb]!") // SS220 EDIT ADDICTION
	log_interact(user, target, "[key_name(user)] began suturing an incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool].")

/datum/surgery_step/suture_incision/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/ru_name_affected_limb = declent_ru_initial(surgery.affected_limb.display_name, PREPOSITIONAL, surgery.affected_limb.display_name) // SS220 EDIT ADDICTION
	var/added_sutures = SEND_SIGNAL(surgery.affected_limb, COMSIG_LIMB_ADD_SUTURES, TRUE)
	if(!added_sutures) //No suture datum to answer the signal
		new /datum/suture_handler(surgery.affected_limb)
		added_sutures = SEND_SIGNAL(surgery.affected_limb, COMSIG_LIMB_ADD_SUTURES, TRUE) //This time, with feeling.

	switch(target_zone)
		if("head")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "skull_surgery_closed")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "skull_surgery_open")
		if("chest")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "chest_surgery_closed")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "chest_surgery_open")

	if(added_sutures & SUTURED_FULLY)
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)]."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать разрез на [ru_name_affected_limb]. It stops hurting."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)].")) // SS220 EDIT ADDICTION

		target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
		log_interact(user, target, "[key_name(user)] finished suturing an incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool], ending [surgery].")
	else
		user.affected_message(target,
			SPAN_NOTICE("Вы завершаете зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], однако некоторые повреждения ещё остаются."), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать разрез на [ru_name_affected_limb], однако вам всё ещё больно!"), // SS220 EDIT ADDICTION
			SPAN_NOTICE("[capitalize(user.declent_ru(NOMINATIVE))] завершает зашивать разрез на [ru_name_affected_limb] [target.declent_ru(GENITIVE)], однако некоторые повреждения ещё остаются.")) // SS220 EDIT ADDICTION

		log_interact(user, target, "[key_name(user)] finished suturing an incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool], ending [surgery].")

	complete(target, surgery)
	target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
	surgery.affected_limb.remove_all_bleeding(TRUE, FALSE)
	target.pain.recalculate_pain()

/datum/surgery_step/suture_incision/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	log_interact(user, target, "[key_name(user)] failed to suture the incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool].")
	return FALSE

//------------------------------------
//for closing incisions early
/datum/surgery_step/suture_incision/abort
	name = "Abort Surgery"
	desc = "suture the incision early"

/datum/surgery_step/suture_incision/abort/skip_step_criteria(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return TRUE //If you opened the wrong limb or you need to close an autopsy incision; this has you covered. Different from amputation abortion.

/datum/surgery_step/suture_incision/abort/success(mob/user, mob/living/carbon/human/target, target_zone, obj/item/tool, tool_type, datum/surgery/surgery)
	var/added_sutures = SEND_SIGNAL(surgery.affected_limb, COMSIG_LIMB_ADD_SUTURES, TRUE)
	if(!added_sutures) //No suture datum to answer the signal
		new /datum/suture_handler(surgery.affected_limb)
		added_sutures = SEND_SIGNAL(surgery.affected_limb, COMSIG_LIMB_ADD_SUTURES, TRUE) //This time, with feeling.

	switch(target_zone)
		if("head")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "skull_surgery_closed")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "skull_surgery_open")
		if("chest")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "chest_surgery_closed")
			target.overlays -= image('icons/mob/humans/dam_human.dmi', "chest_surgery_open")
	if(added_sutures & SUTURED_FULLY)
		user.affected_message(target,
			SPAN_NOTICE("You close the incision on [target]'s [surgery.affected_limb.display_name] with a line of neat sutures."),
			SPAN_NOTICE("[user] closes the incision on your [surgery.affected_limb.display_name] with a line of neat sutures. It stops hurting."),
			SPAN_NOTICE("[user] closes the incision on [target]'s [surgery.affected_limb.display_name] with a line of neat sutures."))

		target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
		log_interact(user, target, "[key_name(user)] finished suturing an incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool], ending [surgery].")
	else
		user.affected_message(target,
			SPAN_NOTICE("You close the incision on [target]'s [surgery.affected_limb.display_name] with a line of neat sutures, but some injuries remain."),
			SPAN_NOTICE("[user] closes the incision on your [surgery.affected_limb.display_name] with a line of neat sutures, but you're still hurting!"),
			SPAN_NOTICE("[user] closes the incision on [target]'s [surgery.affected_limb.display_name] with a line of neat sutures, but some injuries remain."))

		log_interact(user, target, "[key_name(user)] finished suturing an incision in [key_name(target)]'s [surgery.affected_limb.display_name] with [tool], ending [surgery].")

	complete(target, surgery)
	target.incision_depths[target_zone] = SURGERY_DEPTH_SURFACE
	surgery.affected_limb.remove_all_bleeding(TRUE, FALSE)
	target.pain.recalculate_pain()
