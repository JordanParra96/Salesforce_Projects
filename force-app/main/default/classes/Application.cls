/**
 * @description Central place to create the selectors, domains and units of work of the project.
 */
@SuppressWarnings('PMD.FieldNamingConventions')
public with sharing class Application {
  /**
   * @description Creates units of work. List parent objects before their children.
   */
  public static final fflib_Application.UnitOfWorkFactory UnitOfWork = new fflib_Application.UnitOfWorkFactory(
    new List<SObjectType>{
      Case.SObjectType,
      OrderItem.SObjectType,
      Task.SObjectType
    }
  );

  /**
   * @description Creates the class registered for each service interface.
   */
  public static final fflib_Application.ServiceFactory Service = new fflib_Application.ServiceFactory(
    new Map<Type, Type>{ ICaseService.class => CaseServiceImpl.class }
  );

  /**
   * @description Creates the selector registered for each object.
   */
  public static final fflib_Application.SelectorFactory Selector = new fflib_Application.SelectorFactory(
    new Map<SObjectType, Type>{
      Account.SObjectType => AccountsSelector.class,
      Case.SObjectType => CasesSelector.class,
      Employee__c.SObjectType => EmployeeSelector.class,
      FeedItem.SObjectType => FeedItemsSelector.class,
      House__c.SObjectType => HousesSelector.class,
      Opportunity.SObjectType => OpportunitiesSelector.class,
      OrderItem.SObjectType => OrderItemSelector.class,
      PricebookEntry.SObjectType => PricebookEntrySelector.class,
      Private_Object__c.SObjectType => PrivateObjectSelector.class,
      Product2.SObjectType => ProductSelector.class,
      Profile.SObjectType => ProfileSelector.class,
      Task.SObjectType => TaskSelector.class,
      Todo_Item__c.SObjectType => TodoItemSelector.class,
      TopicAssignment.SObjectType => TopicAssignmentsSelector.class,
      User.SObjectType => UsersSelector.class
    }
  );

  /**
   * @description Creates the domain registered for each object.
   */
  public static final fflib_Application.DomainFactory Domain = new fflib_Application.DomainFactory(
    Application.Selector,
    new Map<SObjectType, Type>{
      Account.SObjectType => Accounts.Constructor.class,
      Order.SObjectType => Orders.Constructor.class,
      TopicAssignment.SObjectType => TopicAssignments.Constructor.class
    }
  );
}
