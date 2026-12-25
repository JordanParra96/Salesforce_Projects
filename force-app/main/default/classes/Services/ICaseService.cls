/**
 * @description Operations available for cases.
 */
public interface ICaseService {
  /**
   * @description Closes the cases with the given IDs and sets their Reason field.
   * @param caseIds Set of Case record IDs to close.
   * @param closeReason The reason to set for closing the cases.
   */
  void closeCases(Set<Id> caseIds, String closeReason);
}
