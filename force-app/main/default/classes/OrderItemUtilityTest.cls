/**
 * @description Test class for OrderItemUtility
 */
@IsTest
private class OrderItemUtilityTest {
  /**
   * @description Test method for OrderItemUtility class method addBonusBouquet.
   */
  @IsTest
  static void onBeforeUpdate() {
    Account testAccount = TestFactory.getAccount('Test Account', true);

    Product2 testProduct = TestFactory.generateSpecificProducts(
      new List<String>{ 'BOT-BB-12' },
      true
    )[0];

    Pricebook2 pr = TestFactory.generatePricebooks(1, true)[0];

    String prID2 = Test.getStandardPricebookId();

    Map<String, Object> pbParams = new Map<String, Object>{
      'pbId' => prID2,
      'product' => testProduct,
      'unitPrice' => 100.00,
      'isActive' => true,
      'doInsert' => true
    };

    PricebookEntry standardPbe = TestFactory.getPricebookEntry(pbParams);

    Map<String, Object> orderParams = new Map<String, Object>{
      'account' => testAccount,
      'effectiveDate' => Date.today(),
      'status' => 'Draft',
      'pbId' => prID2,
      'doInsert' => true
    };

    Order testOrder = TestFactory.getOrder(orderParams);

    testOrder.Status = 'Activated';

    Test.startTest();
    update testOrder;
    Test.stopTest();

    List<OrderItem> orderItems = new OrderItemSelector()
      .selectByOrderId(new Set<Id>{ testOrder.Id }, 10);

    System.assertEquals(
      1,
      orderItems.size(),
      'One bonus bouquet should be added to the order'
    );
    System.assertEquals(
      'FREE Bouquet',
      orderItems[0].Description,
      'The description of the bonus bouquet should be "FREE Bouquet"'
    );
    System.assertEquals(
      0.00,
      orderItems[0].UnitPrice,
      'The unit price of the bonus bouquet should be 0.00'
    );
  }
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
