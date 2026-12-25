/**
 * @description Unit tests for CaseServiceImpl. They use mocks, so nothing is saved.
 */
@IsTest(isParallel=true)
private class CaseServiceImplTest {
  /**
   * @description Each case should be closed with the given reason and saved once.
   */
  @IsTest
  static void closesCasesWithReason() {
    // GIVEN
    List<Case> cases = (List<Case>) ATK.prepare(Case.SObjectType, 2)
      .field(Case.Status)
      .repeat('New')
      .mock()
      .get(Case.SObjectType);
    Set<Id> caseIds = new Map<Id, Case>(cases).keySet();

    fflib_ISObjectUnitOfWork uowMock = (fflib_ISObjectUnitOfWork) ATK.mock(
      fflib_ISObjectUnitOfWork.class,
      ATK.withSettings().lenient()
    );
    CasesSelector selectorMock = (CasesSelector) ATK.mock(CasesSelector.class);

    ATK.startStubbing();
    ATK.given(selectorMock.sObjectType()).willReturn(Case.SObjectType);
    ATK.given(selectorMock.selectById(caseIds)).willReturn(cases);
    ATK.stopStubbing();

    Application.UnitOfWork.setMock(uowMock);
    Application.Selector.setMock(selectorMock);

    // WHEN
    Test.startTest();
    new CaseServiceImpl().closeCases(caseIds, 'Resolved');
    Test.stopTest();

    // THEN
    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().times(2))
      .registerDirty(
        ATK.sObjectWith(
          new Map<SObjectField, Object>{
            Case.Status => 'Closed',
            Case.Reason => 'Resolved'
          }
        )
      );
    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().once()).commitWork();
  }
}
