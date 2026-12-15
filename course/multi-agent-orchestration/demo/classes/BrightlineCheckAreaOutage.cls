/**
 * Tech Support Agent's action in the Brightline multi-agent demo.
 * Returns canned outage data so the demo needs no real network system.
 *   BF-1001 -> no outage (troubleshoot at home)
 *   BF-1002 -> active outage (nothing to troubleshoot, share restore time)
 */
public with sharing class BrightlineCheckAreaOutage {
    private static final Map<String, String> OUTAGES = new Map<String, String>{
        'BF-1001' => 'No outage reported in this area. The network is running normally.',
        'BF-1002' => 'Active outage in this area caused by a damaged fiber cable. Crews are on site. Estimated restore time: today by 6:00 PM.'
    };

    public class Request {
        @InvocableVariable(required=true description='Brightline account number')
        public String account_number;
    }

    public class Result {
        @InvocableVariable(description='Whether an outage is active in the area, and the estimated restore time if so')
        public String outage_status;
    }

    @InvocableMethod(
        label='Brightline: Check Area Outage'
        description='Checks for a known network outage at the customer service address'
    )
    public static List<Result> check(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            String key = req.account_number == null ? '' : req.account_number.trim().toUpperCase();
            Result res = new Result();
            res.outage_status = OUTAGES.containsKey(key)
                ? OUTAGES.get(key)
                : 'No account found for ' + req.account_number + '.';
            results.add(res);
        }
        return results;
    }
}
