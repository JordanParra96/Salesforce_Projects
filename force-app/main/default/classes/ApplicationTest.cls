/**
 * @description Test class for Application.
 */
@IsTest
private class ApplicationTest {
  /**
   * @description Each object should be registered with its own selector.
   */
  @IsTest
  static void selectorsMatchTheirObject() {
    List<SObjectType> objectTypes = new List<SObjectType>{
      Account.SObjectType,
      Case.SObjectType,
      Employee__c.SObjectType,
      FeedItem.SObjectType,
      House__c.SObjectType,
      Opportunity.SObjectType,
      OrderItem.SObjectType,
      PricebookEntry.SObjectType,
      Private_Object__c.SObjectType,
      Product2.SObjectType,
      Profile.SObjectType,
      Task.SObjectType,
      Todo_Item__c.SObjectType,
      TopicAssignment.SObjectType,
      User.SObjectType
    };

    for (SObjectType objectType : objectTypes) {
      Assert.areEqual(
        objectType,
        Application.Selector.newInstance(objectType).sObjectType(),
        'Wrong selector for ' + objectType
      );
    }
  }

  /**
   * @description Each object should be registered with its own domain.
   */
  @IsTest
  static void domainsMatchTheirObject() {
    Assert.isInstanceOfType(
      Application.Domain.newInstance(new List<Account>()),
      Accounts.class,
      'Wrong domain for Account'
    );
    Assert.isInstanceOfType(
      Application.Domain.newInstance(new List<Order>()),
      Orders.class,
      'Wrong domain for Order'
    );
    Assert.isInstanceOfType(
      Application.Domain.newInstance(new List<TopicAssignment>()),
      TopicAssignments.class,
      'Wrong domain for TopicAssignment'
    );
  }

  /**
   * @description The unit of work should save the registered records.
   */
  @IsTest
  static void unitOfWorkSavesRecords() {
    fflib_ISObjectUnitOfWork uow = Application.UnitOfWork.newInstance();
    uow.registerNew(new Case(Subject = 'Test Case'));

    Test.startTest();
    uow.commitWork();
    Test.stopTest();

    Assert.areEqual(
      1,
      [SELECT COUNT() FROM Case WHERE Subject = 'Test Case'],
      'Expected the case to be saved'
    );
  }
}
