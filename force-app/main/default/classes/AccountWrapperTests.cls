/**
 * @description Unit tests for AccountWrapper. They use mocks, so nothing is saved.
 */
@IsTest(isParallel=true)
private class AccountWrapperTests {
  /**
   * @description The average should be rounded down when the remainder is under 500.
   */
  @IsTest
  static void roundsDownToTheNearestThousand() {
    AccountWrapper wrapper = buildWrapper(1499.00);

    Test.startTest();
    Decimal average = wrapper.getRoundedAvgPriceOfOpps();
    Test.stopTest();

    Assert.areEqual(1000.00, average, 'The average should be rounded down');
  }

  /**
   * @description The average should be rounded up when the remainder is 500 or more.
   */
  @IsTest
  static void roundsUpToTheNearestThousand() {
    AccountWrapper wrapper = buildWrapper(9500.00);

    Test.startTest();
    Decimal average = wrapper.getRoundedAvgPriceOfOpps();
    Test.stopTest();

    Assert.areEqual(10000.00, average, 'The average should be rounded up');
  }

  /**
   * @description Accounts without opportunities, or with a zero or negative average, should fail.
   */
  @IsTest
  static void failsWithoutPositiveAverage() {
    for (Decimal average : new List<Decimal>{ null, 0.00, -10.00 }) {
      AccountWrapper wrapper = buildWrapper(average);
      try {
        wrapper.getRoundedAvgPriceOfOpps();
        Assert.fail('An exception was expected for the average ' + average);
      } catch (AccountWrapper.AWException e) {
        Assert.areEqual(
          'No won Opportunities',
          e.getMessage(),
          'Wrong message for the average ' + average
        );
      }
    }
  }

  /**
   * @description Only accounts with an average over 100000 should be high priority.
   */
  @IsTest
  static void isHighPriorityOnlyOverTheLimit() {
    Assert.isTrue(
      buildWrapper(101000.00).isHighPriority(),
      'An average over the limit should be high priority'
    );
    Assert.isFalse(
      buildWrapper(100000.00).isHighPriority(),
      'An average equal to the limit should not be high priority'
    );
  }

  private static AccountWrapper buildWrapper(Decimal average) {
    Id accountId = ATK.fakeId(Account.SObjectType);
    OpportunitiesSelector selectorMock = (OpportunitiesSelector) ATK.mock(
      OpportunitiesSelector.class
    );

    ATK.startStubbing();
    ATK.given(selectorMock.sObjectType()).willReturn(Opportunity.SObjectType);
    ATK.given(selectorMock.selectAverageAmountByAccountId(accountId))
      .willReturn(average);
    ATK.stopStubbing();

    Application.Selector.setMock(selectorMock);
    return new AccountWrapper(new Account(Id = accountId));
  }
}
