/**
 * Quote lifecycle: create, add lines, discount with approval threshold,
 * manager decision, acceptance. Totals are recalculated by QuoteLineTrigger
 * through recalculate(), so UI values are never trusted.
 */
public with sharing class QuoteService {

    public static final String DRAFT = 'Draft';
    public static final String PENDING = 'Pending Approval';
    public static final String APPROVED = 'Approved';
    public static final String REJECTED = 'Rejected';
    public static final String ACCEPTED = 'Accepted';

    public static Id createQuote(Id oppId) {
        SecurityService.requireCreate(Quote__c.SObjectType);
        List<Opportunity> opps = [SELECT Id, AccountId FROM Opportunity WHERE Id = :oppId LIMIT 1];
        if (opps.isEmpty()) {
            throw new AuraHandledException('Opportunity not found.');
        }
        Quote__c q = new Quote__c(
            Opportunity__c = oppId,
            Account__c = opps[0].AccountId,
            Status__c = DRAFT,
            Discount_Pct__c = 0,
            Subtotal__c = 0,
            Total__c = 0,
            Valid_Until__c = Date.today().addDays(30)
        );
        insert q;
        AuditService.log('CREATE_QUOTE', 'Quote__c', q.Id, AuditService.OUTCOME_SUCCESS,
                         'Quote created for opportunity ' + oppId);
        return q.Id;
    }

    public static void addLine(Id quoteId, Id productId, Integer qty) {
        SecurityService.requireCreate(Quote_Line__c.SObjectType);
        if (qty == null || qty <= 0) {
            throw new AuraHandledException('Quantity must be greater than zero.');
        }
        Quote__c q = loadEditableQuote(quoteId);
        List<Product_Catalog__c> prods = [SELECT Id, List_Price__c, Active__c FROM Product_Catalog__c
                                          WHERE Id = :productId LIMIT 1];
        if (prods.isEmpty() || !prods[0].Active__c) {
            throw new AuraHandledException('Product is not available for quoting.');
        }
        insert new Quote_Line__c(
            Quote__c = q.Id,
            Product__c = productId,
            Quantity__c = qty,
            Unit_Price__c = prods[0].List_Price__c,
            Line_Total__c = prods[0].List_Price__c * qty
        );
    }

    /** Sets a discount percent 0-100. Above the approval threshold the quote moves to Pending Approval. */
    public static void applyDiscount(Id quoteId, Decimal pct) {
        if (pct == null || pct < 0 || pct > 100) {
            throw new AuraHandledException('Discount must be between 0 and 100 percent.');
        }
        Quote__c q = loadEditableQuote(quoteId);
        Decimal threshold = SettingsService.getDecimal('DISCOUNT_APPROVAL_THRESHOLD', 15);
        q.Discount_Pct__c = pct;
        q.Status__c = pct > threshold ? PENDING : DRAFT;
        update q;
        recalculate(quoteId);
        AuditService.log('APPLY_DISCOUNT', 'Quote__c', quoteId, AuditService.OUTCOME_SUCCESS,
                         'Discount set to ' + pct + '% (threshold ' + threshold + '%)');
    }

    /** Recomputes Subtotal and Total from the lines. Called by QuoteLineTrigger. */
    public static void recalculate(Id quoteId) {
        Decimal subtotal = 0;
        for (AggregateResult ar : [SELECT SUM(Line_Total__c) s FROM Quote_Line__c
                                   WHERE Quote__c = :quoteId]) {
            Object s = ar.get('s');
            subtotal = s == null ? 0 : (Decimal) s;
        }
        Quote__c q = [SELECT Id, Discount_Pct__c FROM Quote__c WHERE Id = :quoteId LIMIT 1];
        Decimal discount = q.Discount_Pct__c == null ? 0 : q.Discount_Pct__c;
        q.Subtotal__c = subtotal;
        q.Total__c = (subtotal * (100 - discount) / 100).setScale(2);
        update q;
    }

    /** Manager-only decision, valid only from Pending Approval. */
    public static void decide(Id quoteId, Boolean approve, String comments) {
        SecurityService.requireManager();
        Quote__c q = [SELECT Id, Status__c FROM Quote__c WHERE Id = :quoteId LIMIT 1];
        if (q.Status__c != PENDING) {
            throw new AuraHandledException('Only quotes pending approval can be decided.');
        }
        q.Status__c = approve ? APPROVED : REJECTED;
        q.Approval_Comments__c = comments;
        update q;
        AuditService.log(approve ? 'APPROVE_QUOTE' : 'REJECT_QUOTE', 'Quote__c', quoteId,
                         AuditService.OUTCOME_SUCCESS, 'Decision recorded');
    }

    /** Customer acceptance, valid only from Approved and before expiry. */
    public static void accept(Id quoteId) {
        Quote__c q = [SELECT Id, Status__c, Valid_Until__c FROM Quote__c WHERE Id = :quoteId LIMIT 1];
        if (q.Status__c != APPROVED && q.Status__c != DRAFT) {
            throw new AuraHandledException('Only Draft or Approved quotes can be accepted.');
        }
        if (q.Valid_Until__c != null && q.Valid_Until__c < Date.today()) {
            throw new AuraHandledException('This quote has expired.');
        }
        q.Status__c = ACCEPTED;
        update q;
        AuditService.log('ACCEPT_QUOTE', 'Quote__c', quoteId, AuditService.OUTCOME_SUCCESS,
                         'Quote accepted');
    }

    private static Quote__c loadEditableQuote(Id quoteId) {
        SecurityService.requireUpdate(Quote__c.SObjectType);
        List<Quote__c> qs = [SELECT Id, Status__c, Discount_Pct__c FROM Quote__c WHERE Id = :quoteId LIMIT 1];
        if (qs.isEmpty()) {
            throw new AuraHandledException('Quote not found.');
        }
        if (qs[0].Status__c == ACCEPTED || qs[0].Status__c == PENDING) {
            throw new AuraHandledException('This quote is locked (' + qs[0].Status__c + ').');
        }
        return qs[0];
    }
}
