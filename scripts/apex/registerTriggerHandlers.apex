/**
 * Registers the Gift Aid package's NPSP Trigger Handler (TDTM) records.
 *
 * An unlocked package cannot create data on install, so run this once after
 * installing or upgrading the package: Developer Console > Debug > Open Execute
 * Anonymous Window, or `sf apex run --file scripts/apex/registerTriggerHandlers.apex`.
 *
 * Safe to re-run. Each handler is matched on Class + Object: an existing record is
 * updated to the values below, a missing one is inserted. Other handlers are untouched.
 *
 * Add one entry to the list for every new TDTM handler the package ships.
 */
List<npsp__Trigger_Handler__c> handlers = new List<npsp__Trigger_Handler__c>{
    new npsp__Trigger_Handler__c(
        Name = 'GiftAidClaim_TDTM',
        npsp__Class__c = 'GiftAidClaim_TDTM',
        npsp__Object__c = 'GiftAidClaim__c',
        npsp__Trigger_Action__c = 'AfterInsert;AfterUpdate',
        npsp__Active__c = true,
        npsp__Asynchronous__c = false,   // must stay false: the handler compares old and new values
        npsp__Load_Order__c = 1,
        npsp__User_Managed__c = true     // NPSP upgrades do not touch user-managed handlers
    )
};

Set<String> classNames = new Set<String>();
for (npsp__Trigger_Handler__c wanted : handlers) {
    classNames.add(wanted.npsp__Class__c);
}

Map<String, npsp__Trigger_Handler__c> existingByKey = new Map<String, npsp__Trigger_Handler__c>();
for (npsp__Trigger_Handler__c th : [
    SELECT Id, npsp__Class__c, npsp__Object__c
    FROM npsp__Trigger_Handler__c
    WHERE npsp__Class__c IN :classNames
]) {
    existingByKey.put(th.npsp__Class__c + '|' + th.npsp__Object__c, th);
}

List<npsp__Trigger_Handler__c> toUpsert = new List<npsp__Trigger_Handler__c>();
for (npsp__Trigger_Handler__c wanted : handlers) {
    npsp__Trigger_Handler__c existing = existingByKey.get(wanted.npsp__Class__c + '|' + wanted.npsp__Object__c);
    if (existing != null) {
        wanted.Id = existing.Id;
    }
    toUpsert.add(wanted);
}
upsert toUpsert;

for (npsp__Trigger_Handler__c th : toUpsert) {
    System.debug(LoggingLevel.INFO, 'Trigger Handler ready: ' + th.npsp__Class__c + ' on ' + th.npsp__Object__c + ' (' + th.Id + ')');
}
