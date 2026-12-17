/**
 * Thin Aura controller for the pipeline screen. Stage rules are in OpportunityService.
 */
public with sharing class OpportunityController {

    @AuraEnabled
    public static List<OpportunityService.StageSummary> pipelineSummary() {
        try {
            return OpportunityService.pipelineSummary();
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }

    @AuraEnabled
    public static void advanceStage(Id oppId, String newStage) {
        try {
            OpportunityService.advanceStage(oppId, newStage);
        } catch (Exception ex) {
            throw CustomerController.toAura(ex);
        }
    }
}
