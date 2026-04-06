//
//  CaseFormMapper.swift
//  Case
//
//  Created by SAIL L1 on 10/03/26.
//
import Foundation

extension CaseFormData {

    func toSaveRequest(caseId: String, isFinalSubmit: Bool) -> SaveCaseFormRequest {
        SaveCaseFormRequest(
            case_id: caseId,
            is_final_submit: isFinalSubmit,
            

            // Page 1
            chief_complaint: chiefComplaint.nilIfEmpty,
            presenting_illness: presentingIllness.nilIfEmpty,
            past_medical_history: pastMedicalHistory.nilIfEmpty,
            medication: medication.nilIfEmpty,

            diet: diet.rawValue.nilIfEmpty,
            smoking: smoking.rawValue.nilIfEmpty,
            pan_chewing: panChewing.rawValue.nilIfEmpty,
            gutkha: gutkha.rawValue.nilIfEmpty,
            thumb_chewing: thumbChewing.rawValue.nilIfEmpty,
            tongue_thrusting: tongueThrusting.rawValue.nilIfEmpty,
            nail_biting: nailBiting.rawValue.nilIfEmpty,
            lip_biting: lipBiting.rawValue.nilIfEmpty,
            mouth_breathing: mouthBreathing.rawValue.nilIfEmpty,

            // Page 2
            treatment_suggestions: treatmentSuggestions.nilIfEmpty,
            treatment_notes: treatmentNotes.nilIfEmpty,
            dental_status: (try? String(data: JSONEncoder().encode(dentalStatus), encoding: .utf8))?.nilIfEmpty,

            // Page 3
            surgical_contraindications: surgicalContraindications.nilIfEmpty,
            teeth_indicated_for_extraction: teethIndicatedForExtraction.nilIfEmpty,
            impacted_teeth_war: impactedTeethWar.nilIfEmpty,
            need_for_orthognathic_surgery: needForOrthognathicSurgery.nilIfEmpty,
            type_of_orthognathic_corrections: typeOfOrthognathicCorrections.nilIfEmpty,
            growth_or_swelling_present: growthOrSwellingPresent.nilIfEmpty,
            page3_treatment_suggestions: page3TreatmentSuggestions.nilIfEmpty,
            page3_notes: page3Notes.nilIfEmpty,

            // Page 4
            missing_teeth: missingTeeth.nilIfEmpty,
            edentulousness: edentulousness.nilIfEmpty,
            acp_pdi_classification: acpPdiClassification.nilIfEmpty,
            abutment_adjunct_therapy: abutmentAdjunctTherapy.nilIfEmpty,
            abutment_inadequate_tooth_structure: abutmentInadequateToothStructure.nilIfEmpty,
            occlusal_evaluation: occlusalEvaluation.nilIfEmpty,
            class_iv_variant: classIVVariant.nilIfEmpty,
            sieberts_classification: siebertsClassification.nilIfEmpty,
            full_mouth_rehab_required: fullMouthRehabRequired.nilIfEmpty,

            // Page 5
            head_shape: headShape.nilIfEmpty,
            face_shape: faceShape.nilIfEmpty,
            arch_shape: archShape.nilIfEmpty,
            palatal_vault: palatalVault.nilIfEmpty,
            dental_malocclusion: dentalMalocclusion.nilIfEmpty,
            skeletal_malocclusion: skeletalMalocclusion.nilIfEmpty,
            chin_prominence: chinProminence.nilIfEmpty,
            nasolabial_angle: nasolabialAngle.nilIfEmpty,
            lip_examination: lipExamination.nilIfEmpty,
            maxilla_features: maxillaFeatures.nilIfEmpty,
            mandible_features: mandibleFeatures.nilIfEmpty,
            interarch_relation: interarchRelation.nilIfEmpty,
            individual_tooth_variations: individualToothVariations.nilIfEmpty,

            // Page 6
            perio_notes: perioNotes.nilIfEmpty,
            perio_chart: (try? String(data: JSONEncoder().encode(perioChart), encoding: .utf8))?.nilIfEmpty,

            // Page 7
            facial_form: facialForm.nilIfEmpty,
            profile_form: profileForm.nilIfEmpty,
            salivary_gland: salivaryGland.nilIfEmpty,
            tm_joint: tmJoint.nilIfEmpty,
            cervical_lymph_nodes: cervicalLymphNodes.nilIfEmpty,
            others: others.nilIfEmpty,

            lip: lip.nilIfEmpty,
            gingiva: gingiva.nilIfEmpty,
            alveolar_mucosa: alveolarMucosa.nilIfEmpty,
            labial_buccal_mucosa: labialBuccalMucosa.nilIfEmpty,
            tongue: tongue.nilIfEmpty,
            floor_of_mouth: floorOfMouth.nilIfEmpty,
            palate: palate.nilIfEmpty,
            oro_pharynx: oroPharynx.nilIfEmpty,

            labial_frenum_upper: labialFrenumUpper.rawValue.nilIfEmpty,
            labial_frenum_lower: labialFrenumLower.rawValue.nilIfEmpty,
            buccal_frenum_upper_left: buccalFrenumUpperLeft.rawValue.nilIfEmpty,
            buccal_frenum_upper_right: buccalFrenumUpperRight.rawValue.nilIfEmpty,
            buccal_frenum_lower_left: buccalFrenumLowerLeft.rawValue.nilIfEmpty,
            buccal_frenum_lower_right: buccalFrenumLowerRight.rawValue.nilIfEmpty,

            lingual_frenum: lingualFrenum.nilIfEmpty
        )
    }
}

private extension String {
    var nilIfEmpty: String? {
        let t = trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}
