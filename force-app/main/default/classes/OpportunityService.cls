/**
 * Opportunity stage rules and pipeline summary. Stage moves are one step forward,
 * or straight to a closed stage; closed opportunities cannot be reopened.
 */
public with sharing class OpportunityService {

    public class StageSummary {
        @AuraEnabled public String stage;
        @AuraEnabled public Integer count;
        @AuraEnabled public Decimal amount;
        public StageSummary(String stage) {
            this.stage = stage;
            this.count = 0;
            this.amount = 0;
        }
    }

    static final List<String> OPEN_ORDER = new List<String>{
        'Prospecting', 'Qualification', 'Proposal', 'Negotiation'
    };

    public static Boolean isAllowedMove(String from, String to) {
        if (from == to) {
            return true;
        }
        if (from == 'Closed Won' || from == 'Closed Lost') {
            return false;
        }
        if (to == 'Closed Won' || to == 'Closed Lost') {
            return true;
        }
        Integer fi = OPEN_ORDER.indexOf(from);
        Integer ti = OPEN_ORDER.indexOf(to);
        return fi >= 0 && ti == fi + 1;
    }

    public static void advanceStage(Id oppId, String newStage) {
        SecurityService.requireUpdate(Opportunity.SObjectType);
        List<Opportunity> opps = [SELECT Id, StageName FROM Opportunity WHERE Id = :oppId LIMIT 1];
        if (opps.isEmpty()) {
            throw new AuraHandledException('Opportunity not found.');
        }
        String oldStage = opps[0].StageName;
        if (!isAllowedMove(oldStage, newStage)) {
            throw new AuraHandledException('Cannot move from ' + oldStage + ' to ' + newStage + '.');
        }
        opps[0].StageName = newStage;
        update opps[0];
        AuditService.log('ADVANCE_STAGE', 'Opportunity', oppId, AuditService.OUTCOME_SUCCESS,
                         oldStage + ' to ' + newStage);
    }

    public static List<StageSummary> pipelineSummary() {
        SecurityService.requireRead(Opportunity.SObjectType);
        Map<String, StageSummary> byStage = new Map<String, StageSummary>();
        for (String s : OPEN_ORDER) {
            byStage.put(s, new StageSummary(s));
        }
        byStage.put('Closed Won', new StageSummary('Closed Won'));
        byStage.put('Closed Lost', new StageSummary('Closed Lost'));
        for (Opportunity o : [SELECT StageName, Amount FROM Opportunity LIMIT 5000]) {
            StageSummary ss = byStage.get(o.StageName);
            if (ss != null) {
                ss.count = ss.count + 1;
                ss.amount = ss.amount + (o.Amount == null ? 0 : o.Amount);
            }
        }
        return byStage.values();
    }
}
