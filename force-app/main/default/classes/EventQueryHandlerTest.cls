/**
 * @description Test class for EventQueryHandler.
 */
@IsTest(isParallel=true)
private class EventQueryHandlerTest {
  /**
   * @description Real events are not visible in tests, so the list should be empty.
   */
  @IsTest
  static void getReportEvents() {
    Test.startTest();
    List<ReportEvent> events = EventQueryHandler.getReportEvents();
    Test.stopTest();
    Assert.areEqual(0, events.size(), 'Expected no events in a test');
  }
}
