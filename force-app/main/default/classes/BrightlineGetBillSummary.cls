/**
 * The single action in the Brightline multi-agent demo.
 * Returns canned bill data so the demo needs no real billing system.
 */
public with sharing class BrightlineGetBillSummary {
    private static final Map<String, String> BILLS = new Map<String, String>{
        'BF-1001' => 'Total due $99.99 on the 28th: Fiber 500 plan $79.99, router rental $10.00, late fee $10.00 (last bill paid 6 days late).',
        'BF-1002' => 'Total due $64.99 on the 15th: Fiber 300 plan $64.99. No extra charges.'
    };

    public class Request {
        @InvocableVariable(required=true description='Brightline account number')
        public String account_number;
    }

    public class Result {
        @InvocableVariable(description='Plain-text summary of the latest bill')
        public String bill_summary;
    }

    @InvocableMethod(label='Brightline: Get Bill Summary' description='Returns the latest bill for an account')
    public static List<Result> getBill(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            String key = req.account_number == null ? '' : req.account_number.trim().toUpperCase();
            Result res = new Result();
            res.bill_summary = BILLS.containsKey(key) ? BILLS.get(key) : 'No account found for ' + req.account_number + '.';
            results.add(res);
        }
        return results;
    }
}
