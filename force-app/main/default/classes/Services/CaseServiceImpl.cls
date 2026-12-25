/**
 * @description Implementation of the case operations.
 */
public with sharing class CaseServiceImpl implements ICaseService {
  /**
   * @description Closes the cases with the given IDs and sets their Reason field.
   * @param caseIds Set of Case record IDs to close.
   * @param closeReason The reason to set for closing the cases.
   */
  public void closeCases(Set<Id> caseIds, String closeReason) {
    fflib_ISObjectUnitOfWork uow = Application.UnitOfWork.newInstance();
    CasesSelector selector = (CasesSelector) Application.Selector.newInstance(
      Case.SObjectType
    );

    for (Case caseToClose : selector.selectById(caseIds)) {
      caseToClose.Status = 'Closed';
      caseToClose.Reason = closeReason;
      uow.registerDirty(caseToClose);
    }
    uow.commitWork();
  }
}
