/**
 * @description OrderItemUtility class to add a free bouquet when an order is activated
 */
public with sharing class OrderItemUtility {
  /**
   * @description Class method to add a bonus bouquet to an order when its status is updated to 'Activated'.
   * @param ordersFromTrigger List of Order records from the trigger context.
   */
  public static void addBonusBouquet(List<Order> ordersFromTrigger) {
    // Keep only the orders being activated
    List<Order> activatedOrders = new List<Order>();
    Set<Id> pricebookIds = new Set<Id>();
    for (Order currentOrder : ordersFromTrigger) {
      if (currentOrder.Status == 'Activated') {
        activatedOrders.add(currentOrder);
        pricebookIds.add(currentOrder.Pricebook2Id);
      }
    }
    if (activatedOrders.isEmpty()) {
      return;
    }

    ProductSelector products = (ProductSelector) Application.Selector.newInstance(
      Product2.SObjectType
    );
    List<Product2> bonusProducts = products.selectByProductCode(
      new Set<String>{ 'BOT-BB-12' },
      1
    );
    if (bonusProducts.isEmpty()) {
      return;
    }

    // Find the bouquet entry of each pricebook
    PricebookEntrySelector entries = (PricebookEntrySelector) Application.Selector.newInstance(
      PricebookEntry.SObjectType
    );
    Map<Id, Id> entryIdByPricebookId = new Map<Id, Id>();
    for (
      PricebookEntry entry : entries.selectActiveByProductAndPricebook(
        new Set<Id>{ bonusProducts[0].Id },
        pricebookIds
      )
    ) {
      entryIdByPricebookId.put(entry.Pricebook2Id, entry.Id);
    }

    fflib_ISObjectUnitOfWork uow = Application.UnitOfWork.newInstance();
    for (Order currentOrder : activatedOrders) {
      Id entryId = entryIdByPricebookId.get(currentOrder.Pricebook2Id);
      if (entryId == null) {
        continue;
      }
      uow.registerNew(
        new OrderItem(
          OrderId = currentOrder.Id,
          PricebookEntryId = entryId,
          numberOfFlowers__c = 3,
          Description = 'FREE Bouquet',
          Quantity = 1,
          colorTheme__c = 'Spectacular Sunset',
          percentOfOpening__c = 0,
          UnitPrice = 0.00
        )
      );
    }
    uow.commitWork();
  }
}
