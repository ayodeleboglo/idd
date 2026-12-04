// IDD Support Platform - requirements and structure model (SysML v2 textual notation)
//
// STATUS: DRAFT. This file has NOT been imported into a conformant SysML v2 tool.
// Expect syntax corrections on first import. See docs/architecture/adr/0002-sysml-v2-text-as-source.md
//
// PURPOSE
//   Hold the requirements and the satisfy links that the regulatory matrix and the
//   YAML rule sets depend on. Requirement IDs here are the IDs used in
//   docs/compliance/regulatory-matrix.md and in the rules' `requirements:` fields.
//
// CONVENTIONS
//   - Requirement IDs are stable: REQ-001 .. REQ-00n. Never renumber; retire instead.
//   - Each requirement carries its source and verification method as metadata.
//   - Rules reference requirements, not the reverse, so the rule base can change
//     without editing the model.

package IDDSupportPlatform {

    import ScalarValues::*;

    // ---------------------------------------------------------------------
    // External actors
    // ---------------------------------------------------------------------

    part def DirectSupportProfessional;
    part def Supervisor;
    part def Clinician;
    part def ComplianceOfficer;
    part def CareManager;
    part def FamilyOrGuardian;
    part def RegulatorSystem;
    part def PayerSystem;

    // ---------------------------------------------------------------------
    // System structure
    // ---------------------------------------------------------------------

    part def Platform {
        part peopleAndPlans : PeopleAndPlans;
        part scheduling : Scheduling;
        part documentation : Documentation;
        part incidents : IncidentManagement;
        part rules : RuleService;
        part outcomes : Outcomes;
        part audit : AuditService;
    }

    part def PeopleAndPlans {
        attribute planVersioning : Boolean = true;
        attribute consentPerVersion : Boolean = true;
    }

    part def Scheduling;
    part def Documentation;
    part def IncidentManagement;
    part def RuleService {
        attribute ruleSetVersioned : Boolean = true;
        attribute rulesCiteRequirement : Boolean = true;
    }
    part def Outcomes;
    part def AuditService {
        attribute appendOnly : Boolean = true;
    }

    // ---------------------------------------------------------------------
    // Requirements
    // ---------------------------------------------------------------------

    requirement def PersonRecord {
        doc /* The system records each person's identity, communication needs,
               and the jurisdiction-programme binding under which they are served,
               without discarding information about the person's own choices. */
        attribute id : String = "REQ-001";
        attribute source : String = "S40 CRPD Art. 19; S12 HCBS Settings Rule";
        attribute verification : String = "test";
    }

    requirement def SupportedDecisionMaking {
        doc /* The system records who supports the person in each decision area,
               on what basis, and records consent per plan version rather than
               a single global guardianship flag. */
        attribute id : String = "REQ-002";
        attribute source : String = "S40 CRPD Art. 12";
        attribute verification : String = "test, design review";
    }

    requirement def PlanVersionIntegrity {
        doc /* Every plan is versioned. Approved versions are immutable. Any
               historical note can name the version in force on its date. */
        attribute id : String = "REQ-003";
        attribute source : String = "S23 Part 636; S13 Part 11 (benchmark)";
        attribute verification : String = "test";
    }

    requirement def IncidentCaptureAndFiling {
        doc /* The system captures incidents offline-capable, persists before
               validation, evaluates jurisdiction obligations on submission and
               on reclassification, and records each regulatory filing with
               actor, time and reference. */
        attribute id : String = "REQ-004";
        attribute source : String = "S21 Part 624; S22 Part 625; S24 IRMA";
        attribute verification : String = "test, rule tests";
    }

    requirement def ScopedAccess {
        doc /* Access is role-based and person-scoped. Clinical plans are
               restricted to clinical roles. Minimum necessary applies. */
        attribute id : String = "REQ-005";
        attribute source : String = "S10 HIPAA Security Rule";
        attribute verification : String = "test";
    }

    requirement def AuditTrail {
        doc /* Every create, change and delete records actor, time, record,
               before value, after value and reason. Entries are append-only
               and not user-editable. */
        attribute id : String = "REQ-006";
        attribute source : String = "S10 HIPAA; S11 NIST SP 800-66; S13 Part 11 (benchmark)";
        attribute verification : String = "test";
    }

    requirement def OutcomeRollup {
        doc /* Documented support and plan goals roll up to quality-of-life
               indicators per person and per programme. */
        attribute id : String = "REQ-007";
        attribute source : String = "S41 CQL; S42 Schalock and Verdugo";
        attribute verification : String = "test";
    }

    requirement def HealthDataAlignment {
        doc /* Core entities map to FHIR resources so that exchange is possible
               without redesign. */
        attribute id : String = "REQ-008";
        attribute source : String = "S54 HL7 FHIR";
        attribute verification : String = "design review";
    }

    requirement def JurisdictionExtensibility {
        doc /* A new jurisdiction is added by configuration and rule sets only.
               No application code change is permitted for a new jurisdiction. */
        attribute id : String = "REQ-009";
        attribute source : String = "ADR-0003; internal design decision";
        attribute verification : String = "demonstration";
    }

    // ---------------------------------------------------------------------
    // Requirement usages and satisfy links
    // ---------------------------------------------------------------------

    requirement personRecord : PersonRecord;
    requirement supportedDecisionMaking : SupportedDecisionMaking;
    requirement planVersionIntegrity : PlanVersionIntegrity;
    requirement incidentCapture : IncidentCaptureAndFiling;
    requirement scopedAccess : ScopedAccess;
    requirement auditTrail : AuditTrail;
    requirement outcomeRollup : OutcomeRollup;
    requirement healthDataAlignment : HealthDataAlignment;
    requirement jurisdictionExtensibility : JurisdictionExtensibility;

    part platform : Platform {
        satisfy personRecord;
        satisfy supportedDecisionMaking;
        satisfy planVersionIntegrity;
        satisfy incidentCapture;
        satisfy scopedAccess;
        satisfy auditTrail;
        satisfy outcomeRollup;
        satisfy healthDataAlignment;
        satisfy jurisdictionExtensibility;
    }

    // ---------------------------------------------------------------------
    // Notes
    // ---------------------------------------------------------------------
    // REQ-004 is the requirement most likely to change: the OPWDD filing
    // mechanism (assisted entry vs API to IRMA) is undecided, and the
    // notification deadline is unconfirmed. See open items O-02 and O-05.
}
