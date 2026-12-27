/**
 * @description  Service class for handling House__c records.
 */
public with sharing class HouseService {
  /**
   * @description Retrieves a list of House__c records with selected fields, limited to 10.
   * @return List of House__c records.
   */
  @AuraEnabled(cacheable=true)
  public static List<House__c> getRecords() {
    try {
      HousesSelector houses = (HousesSelector) Application.Selector.newInstance(
        House__c.SObjectType
      );
      return houses.selectAll(10);
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }
}
