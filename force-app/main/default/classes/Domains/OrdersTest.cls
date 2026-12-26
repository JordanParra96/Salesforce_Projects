/**
 * @description Integration tests for the Order trigger. They save real records.
 */
@IsTest
private class OrdersTest {
  /**
   * @description Each order should get the bouquet from its own pricebook.
   */
  @IsTest
  static void usesThePricebookOfEachOrder() {
    Account testAccount = TestFactory.getAccount('Test Account', true);
    Product2 testProduct = TestFactory.generateSpecificProducts(
      new List<String>{ 'BOT-BB-12' },
      true
    )[0];
    Id standardPricebookId = Test.getStandardPricebookId();
    Id customPricebookId = TestFactory.generatePricebooks(1, true)[0].Id;

    Map<Id, Id> pricebookIdByOrderId = new Map<Id, Id>();
    List<Order> ordersToActivate = new List<Order>();
    for (
      Id pricebookId : new List<Id>{ standardPricebookId, customPricebookId }
    ) {
      TestFactory.getPricebookEntry(
        new Map<String, Object>{
          'pbId' => pricebookId,
          'product' => testProduct,
          'unitPrice' => 100.00,
          'isActive' => true,
          'doInsert' => true
        }
      );
      Order draftOrder = TestFactory.getOrder(
        new Map<String, Object>{
          'account' => testAccount,
          'effectiveDate' => Date.today(),
          'status' => 'Draft',
          'pbId' => pricebookId,
          'doInsert' => true
        }
      );
      pricebookIdByOrderId.put(draftOrder.Id, pricebookId);
      ordersToActivate.add(new Order(Id = draftOrder.Id, Status = 'Activated'));
    }

    Test.startTest();
    update ordersToActivate;
    Test.stopTest();

    List<OrderItem> bouquets = [
      SELECT OrderId, PricebookEntry.Pricebook2Id
      FROM OrderItem
      WHERE OrderId IN :pricebookIdByOrderId.keySet()
    ];
    Assert.areEqual(2, bouquets.size(), 'Each order should get one bouquet');
    for (OrderItem bouquet : bouquets) {
      Assert.areEqual(
        pricebookIdByOrderId.get(bouquet.OrderId),
        bouquet.PricebookEntry.Pricebook2Id,
        'The bouquet should come from the pricebook of its order'
      );
    }
  }
}
