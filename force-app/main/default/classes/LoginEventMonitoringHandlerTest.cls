/**
 * @description Test class for LoginEventMonitoringHandler.
 */
@IsTest(isParallel=true)
private class LoginEventMonitoringHandlerTest {
  /**
   * @description Real events are not visible in tests, so the list should be empty.
   */
  @IsTest
  static void getLoginEvents() {
    Test.startTest();
    List<LoginEvent> events = LoginEventMonitoringHandler.getLoginEvents();
    Test.stopTest();
    Assert.areEqual(0, events.size(), 'Expected no events in a test');
  }
}
