/**
 * @description Stub provider for AccountWrapper.
 */
@isTest
public class AccountWrapperMock implements System.StubProvider {
  public static Boolean isHighPriorityReturn = false;

  /**
   * @description Returns the stubbed value for each AccountWrapper method.
   * @param stubbedObject The stubbed object.
   * @param stubbedMethodName The name of the invoked method.
   * @param returnType The return type of the invoked method.
   * @param listOfParamTypes The parameter types of the invoked method.
   * @param listOfParamNames The parameter names of the invoked method.
   * @param listOfArgs The arguments passed to the invoked method.
   * @return The stubbed value.
   */
  @SuppressWarnings('PMD.ExcessiveParameterList')
  public Object handleMethodCall(
    Object stubbedObject,
    String stubbedMethodName,
    Type returnType,
    List<Type> listOfParamTypes,
    List<String> listOfParamNames,
    List<Object> listOfArgs
  ) {
    switch on stubbedMethodName {
      when 'getRoundedAvgPriceOfOpps' {
        return 1000.00;
      }
      when 'isHighPriority' {
        return isHighPriorityReturn;
      }
    }
    return 'catchall';
  }
}
