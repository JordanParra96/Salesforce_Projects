/**
 * @description Service class for handling Case operations such as closing cases.
 */
public with sharing class CaseService {
  /**
   * @description Closes the cases with the given IDs and sets their Reason field.
   * @param caseIds Set of Case record IDs to close.
   * @param closeReason The reason to set for closing the cases.
   */
  public static void closeCases(Set<Id> caseIds, String closeReason) {
    service().closeCases(caseIds, closeReason);
  }

  private static ICaseService service() {
    return (ICaseService) Application.Service.newInstance(ICaseService.class);
  }
}
