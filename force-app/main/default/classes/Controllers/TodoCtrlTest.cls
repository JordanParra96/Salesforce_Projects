/**
 * @description Unit tests for TodoCtrl. They use mocks, so nothing is saved.
 */
@IsTest(isParallel=true)
private class TodoCtrlTest {
  /**
   * @description The incomplete items of the given record should be returned.
   */
  @IsTest
  static void returnsTheItemsOfTheRecord() {
    String recordId = ATK.fakeId(Account.SObjectType);
    List<Todo_Item__c> items = new List<Todo_Item__c>{
      new Todo_Item__c(Id = ATK.fakeId(Todo_Item__c.SObjectType)),
      new Todo_Item__c(Id = ATK.fakeId(Todo_Item__c.SObjectType))
    };
    TodoItemSelector selectorMock = (TodoItemSelector) ATK.mock(
      TodoItemSelector.class
    );
    ATK.startStubbing();
    ATK.given(selectorMock.sObjectType()).willReturn(Todo_Item__c.SObjectType);
    ATK.given(
        selectorMock.selectByRelatedRecordIdAndIsNotComplete(
          new Set<String>{ recordId },
          100
        )
      )
      .willReturn(items);
    ATK.stopStubbing();
    Application.Selector.setMock(selectorMock);

    Test.startTest();
    List<Todo_Item__c> result = TodoCtrl.getTodoItems(recordId);
    Test.stopTest();

    Assert.areEqual(items, result, 'Should return the items of the record');
  }
}
