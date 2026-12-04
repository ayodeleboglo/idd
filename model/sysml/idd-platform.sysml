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
        doc /*
         * REQ-004 — Incident capture, review and regulatory filing.
         *
         * The system shall:
         *   E-1  capture an incident from a mobile client with no network connection,
         *        and persist it locally until transmission succeeds;
         *   E-2  persist the incident on the server before evaluating any rule, so a
         *        validation failure prompts for missing information without discarding
         *        the report (a safety report must never be lost to a form error);
         *   E-3  pre-fill what the system already knows (person, shift, location, time,
         *        reporter, jurisdiction-programme binding) and never ask the reporter to
         *        re-key it;
         *   E-4  offer only the incident categories defined for the person's jurisdiction
         *        and programme, never a global category list;
         *   E-5  evaluate the jurisdiction rule set on submission AND on every
         *        reclassification, because a category can change after review and a
         *        filing obligation may exist only after that change;
         *   E-6  record each regulatory filing as a first-class record: channel used,
         *        who filed, when, and the reference returned;
         *   E-7  monitor every deadline it creates and escalate a breach without a human
         *        trigger, treating a missed regulatory deadline as a system defect;
         *   E-8  retain the category and rules version in force at the time of the
         *        incident, so a historical incident is judged by the rules of its date.
         *
         * Boundary: the system does not decide whether an incident is reportable in a
         * legal sense. It applies the agency's configured reading of the regulation and
         * routes the decision to a human role. Legal reportability is the agency's call.
         */
        attribute id : String = "REQ-004";
        attribute source : String = "S21 Part 624; S22 Part 625; S24 IRMA; S31 DC14; S32 NJ guide; S39 DT101";
        attribute verification : String = "test, rule tests, integration test (filing adapter)";
        attribute priority : String = "critical";
        attribute rationale : String = "Missed or late incident reporting is the highest-severity failure mode in this domain: it is a regulatory breach, a safeguarding failure and a liability exposure at once.";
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

    requirement def IncidentLevelClassification {
        doc /*
         * REQ-010 — Jurisdiction-specific incident classification and deadlines.
         *
         * Levels, their definitions and their deadlines differ between jurisdictions and
         * must not be a global enum in code. New York and New Jersey already differ:
         * New Jersey defines A+, A and B levels with distinct clocks; New York's
         * categories come from a different instrument entirely.
         *
         * The system shall:
         *   L-1  store the level set and deadline clocks as jurisdiction configuration;
         *   L-2  compute a deadline from the level plus the jurisdiction's stated clock
         *        (incident time or discovery time — these are not interchangeable);
         *   L-3  where two official documents describe the same level differently,
         *        surface the conflict as a configuration decision rather than picking one
         *        silently. New Jersey Level B currently has exactly this problem
         *        (S32: following day; S33: within 24 hours of learning);
         *   L-4  keep the level used at filing with the incident, immutably.
         */
        attribute id : String = "REQ-010";
        attribute source : String = "S32 NJ quick guide; S33 NJ care management; S21 NY Part 624";
        attribute verification : String = "test, rule tests";
        attribute priority : String = "critical";
    }

    requirement def NotificationFanOut {
        doc /*
         * REQ-011 — Notification obligations, including time-bound guardian contact.
         *
         * The system shall:
         *   N-1  derive the notification set from jurisdiction, level and role rather than
         *        hardcoding recipients;
         *   N-2  support time-bound notifications, at minimum guardian contact within two
         *        hours where the jurisdiction requires it (New Jersey, S32/S35);
         *   N-3  record delivery attempts and outcomes, because "we told the guardian" is a
         *        claim the agency must evidence;
         *   N-4  support an immediate phone-call obligation where the jurisdiction requires
         *        one (abuse hotline, S32), recording who called, when and to which number;
         *   N-5  never treat a failed notification as delivered; a failed notification
         *        raises an alert rather than closing the obligation.
         */
        attribute id : String = "REQ-011";
        attribute source : String = "S32 NJ quick guide; S35 Stephen Komninos' Law; S22 NY Part 625";
        attribute verification : String = "test";
        attribute priority : String = "critical";
    }

    requirement def FilingChannelAdapter {
        doc /*
         * REQ-012 — Channel-specific regulatory filing.
         *
         * Filing mechanisms differ and are not interchangeable: New Jersey routes initial
         * reports to ORM through UpDoc and follow-ups to NJIRMS where the agency has
         * access (S30, S36, S37); New York files through IRMA (S24). No public API is
         * documented for either in this project's research.
         *
         * The system shall:
         *   F-1  implement filing as a per-jurisdiction adapter, so a new channel is a new
         *        adapter and not a change to the incident domain;
         *   F-2  support assisted filing (prepare, guide, confirm) where no API exists,
         *        recording the human who filed and the reference returned;
         *   F-3  record channel, timestamp, filer and reference for every filing;
         *   F-4  never mark an incident filed on a failed submission, and never silently
         *        drop a filing attempt;
         *   F-5  keep filing status independent of review status, because an incident can
         *        be reviewed and not yet filed, or filed and still open.
         */
        attribute id : String = "REQ-012";
        attribute source : String = "S24 IRMA; S30/S36/S37 NJ UpDoc and NJIRMS";
        attribute verification : String = "test, integration test";
        attribute priority : String = "high";
    }

    requirement def ScopedConsent {
        doc /*
         * REQ-013 — Consent is a scoped grant, not a flag.
         *
         * The system shall:
         *   G-1  record a grant against one scope (goal, treatment, support activity,
         *        data sharing or restriction), never a global "consented" boolean;
         *   G-2  record the granter kind (self, guardian, committee, court, emergency),
         *        the basis asserted, and the effective dates;
         *   G-3  require a reference to inspectable evidence when the granter is not
         *        the person, because a third party's authority is the record an
         *        inspection asks for;
         *   G-4  record the person's assent separately, including ABSENT and REFUSED,
         *        and never overwrite a refusal with a consent;
         *   G-5  treat withdrawal as a transition that preserves the grant's history,
         *        never a deletion;
         *   G-6  never infer authority from a relationship, and never determine
         *        capacity. Capacity is a clinical or legal determination.
         */
        attribute id : String = "REQ-013";
        attribute source : String = "S40 CRPD Art. 12; S12 HCBS Settings Rule; design decision (stakeholders.md)";
        attribute verification : String = "test (C-01..C-12), design review";
        attribute priority : String = "high";
    }

    requirement def AuthorityDomainConfiguration {
        doc /* REQ-014 — Which decision domains a guardian, committee or court may
               decide is a property of the jurisdiction, held in the rule sets
               (ADR-0001, ADR-0003), never an enum or an if-statement in code.
               The system records who asserted what, on what basis. */
        attribute id : String = "REQ-014";
        attribute source : String = "S12 HCBS Settings Rule; ADR-0001; ADR-0003";
        attribute verification : String = "demonstration (fourth jurisdiction), rule tests";
        attribute priority : String = "medium";
    }

    requirement def FacilitiesAccessIsolation {
        doc /* REQ-015 — Staff whose work is the physical home (maintenance,
               housekeeping) access work orders and location data only. They see no
               support plan, no consent record, no incident narrative and no clinical
               record, and their access is limited to the locations they serve.
               Minimum necessary is a benchmark here, not a compliance claim. */
        attribute id : String = "REQ-015";
        attribute source : String = "S10 minimum necessary (benchmark); stakeholders.md S-09, S-10, S-30";
        attribute verification : String = "test (role and scope tests), design review";
        attribute priority : String = "high";
    }

    requirement def HomeAndWorkOrder {
        doc /* REQ-016 — The system records homes as places and work orders raised
               against them, so an incident can name a location and facilities work
               can be tracked without granting access to care records. */
        attribute id : String = "REQ-016";
        attribute source : String = "Design decision; no external obligation asserted";
        attribute verification : String = "test";
        attribute priority : String = "medium";
    }

    // ---------------------------------------------------------------------
    // Requirement usages and satisfy links
    // ---------------------------------------------------------------------

    requirement personRecord : PersonRecord;
    requirement supportedDecisionMaking : SupportedDecisionMaking;
    requirement planVersionIntegrity : PlanVersionIntegrity;
    requirement incidentCapture : IncidentCaptureAndFiling;
    requirement incidentLevelClassification : IncidentLevelClassification;
    requirement notificationFanOut : NotificationFanOut;
    requirement filingChannelAdapter : FilingChannelAdapter;
    requirement scopedAccess : ScopedAccess;
    requirement auditTrail : AuditTrail;
    requirement outcomeRollup : OutcomeRollup;
    requirement healthDataAlignment : HealthDataAlignment;
    requirement jurisdictionExtensibility : JurisdictionExtensibility;
    requirement scopedConsent : ScopedConsent;
    requirement authorityDomainConfiguration : AuthorityDomainConfiguration;
    requirement facilitiesAccessIsolation : FacilitiesAccessIsolation;
    requirement homeAndWorkOrder : HomeAndWorkOrder;

    part platform : Platform {
        satisfy personRecord;
        satisfy supportedDecisionMaking;
        satisfy planVersionIntegrity;
        satisfy incidentCapture;
        satisfy incidentLevelClassification;
        satisfy notificationFanOut;
        satisfy filingChannelAdapter;
        satisfy scopedAccess;
        satisfy auditTrail;
        satisfy outcomeRollup;
        satisfy healthDataAlignment;
        satisfy jurisdictionExtensibility;
        satisfy scopedConsent;
        satisfy authorityDomainConfiguration;
        satisfy facilitiesAccessIsolation;
        satisfy homeAndWorkOrder;
    }

    // ---------------------------------------------------------------------
    // Notes
    // ---------------------------------------------------------------------
    // REQ-004 is expanded here because it is the requirement carrying the highest
    // severity: a missed or late report is a regulatory breach and a safeguarding
    // failure at once. Its E-5 clause (re-evaluate on reclassification) exists because
    // classification is not a one-time form field - that is where real systems fail.
    //
    // REQ-010 and REQ-012 exist because New Jersey research showed that level sets,
    // deadline clocks and filing channels differ structurally from New York, not just
    // in values. That is evidence for the rule base, and it is why neither can be a
    // global enum in code.
    //
    // Known contradiction: NJ Level B is described differently by S32 and S33.
    // It is recorded as a configuration decision (L-3), not resolved here.
}
