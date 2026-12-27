/**
 * @description Unit tests for HouseService. They use mocks, so nothing is saved.
 */
@IsTest(isParallel=true)
private class HouseServiceTest {
  /**
   * @description The houses found by the selector should be returned.
   */
  @IsTest
  static void returnsTheHousesOfTheSelector() {
    List<House__c> houses = new List<House__c>{
      new House__c(Id = ATK.fakeId(House__c.SObjectType)),
      new House__c(Id = ATK.fakeId(House__c.SObjectType))
    };
    HousesSelector selectorMock = (HousesSelector) ATK.mock(
      HousesSelector.class
    );
    ATK.startStubbing();
    ATK.given(selectorMock.sObjectType()).willReturn(House__c.SObjectType);
    ATK.given(selectorMock.selectAll(10)).willReturn(houses);
    ATK.stopStubbing();
    Application.Selector.setMock(selectorMock);

    Test.startTest();
    List<House__c> result = HouseService.getRecords();
    Test.stopTest();

    Assert.areEqual(houses, result, 'Should return the houses found');
  }

  /**
   * @description Any error should reach the component as an AuraHandledException.
   */
  @IsTest
  static void convertsErrorsToAuraHandledException() {
    HousesSelector selectorMock = (HousesSelector) ATK.mock(
      HousesSelector.class
    );
    ATK.startStubbing();
    ATK.given(selectorMock.sObjectType()).willReturn(House__c.SObjectType);
    ATK.given(selectorMock.selectAll(10))
      .willThrow(new QueryException('Query failed'));
    ATK.stopStubbing();
    Application.Selector.setMock(selectorMock);

    Test.startTest();
    try {
      HouseService.getRecords();
      Assert.fail('An exception was expected');
    } catch (Exception e) {
      Assert.isInstanceOfType(
        e,
        AuraHandledException.class,
        'Wrong exception type'
      );
    }
    Test.stopTest();
  }
}
