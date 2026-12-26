/**
 * @description Unit tests for OrderItemUtility. They use mocks, so nothing is saved.
 */
@IsTest(isParallel=true)
private class OrderItemUtilityTest {
  static final Id PRODUCT_ID = ATK.fakeId(Product2.SObjectType);
  static final Id PRICEBOOK_ID = ATK.fakeId(Pricebook2.SObjectType);
  static final Id ENTRY_ID = ATK.fakeId(PricebookEntry.SObjectType);

  static fflib_ISObjectUnitOfWork uowMock;

  /**
   * @description An activated order should get the bouquet of its pricebook.
   */
  @IsTest
  static void addsBouquetToActivatedOrder() {
    setMocks(new List<Product2>{ new Product2(Id = PRODUCT_ID) });
    Order activatedOrder = buildOrder('Activated', PRICEBOOK_ID);

    Test.startTest();
    OrderItemUtility.addBonusBouquet(new List<Order>{ activatedOrder });
    Test.stopTest();

    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().once())
      .registerNew(
        ATK.sObjectWith(
          new Map<SObjectField, Object>{
            OrderItem.OrderId => activatedOrder.Id,
            OrderItem.PricebookEntryId => ENTRY_ID,
            OrderItem.Description => 'FREE Bouquet',
            OrderItem.UnitPrice => 0.00
          }
        )
      );
    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().once()).commitWork();
  }

  /**
   * @description An order that is not activated should not get the bouquet.
   */
  @IsTest
  static void skipsOrdersNotActivated() {
    setMocks(new List<Product2>{ new Product2(Id = PRODUCT_ID) });

    Test.startTest();
    OrderItemUtility.addBonusBouquet(
      new List<Order>{ buildOrder('Draft', PRICEBOOK_ID) }
    );
    Test.stopTest();

    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().never())
      .registerNew(ATK.anySObject());
  }

  /**
   * @description Nothing should be added when the bouquet product does not exist.
   */
  @IsTest
  static void skipsWhenBouquetDoesNotExist() {
    setMocks(new List<Product2>());

    Test.startTest();
    OrderItemUtility.addBonusBouquet(
      new List<Order>{ buildOrder('Activated', PRICEBOOK_ID) }
    );
    Test.stopTest();

    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().never())
      .registerNew(ATK.anySObject());
  }

  /**
   * @description An order should be skipped when its pricebook has no bouquet.
   */
  @IsTest
  static void skipsPricebookWithoutBouquet() {
    setMocks(new List<Product2>{ new Product2(Id = PRODUCT_ID) });
    Id otherPricebookId = ATK.fakeId(Pricebook2.SObjectType);

    Test.startTest();
    OrderItemUtility.addBonusBouquet(
      new List<Order>{ buildOrder('Activated', otherPricebookId) }
    );
    Test.stopTest();

    ((fflib_ISObjectUnitOfWork) ATK.then(uowMock).should().never())
      .registerNew(ATK.anySObject());
  }

  private static Order buildOrder(String status, Id pricebookId) {
    return new Order(
      Id = ATK.fakeId(Order.SObjectType),
      Status = status,
      Pricebook2Id = pricebookId
    );
  }

  private static void setMocks(List<Product2> products) {
    ATK.MockSettings lenient = ATK.withSettings().lenient();
    uowMock = (fflib_ISObjectUnitOfWork) ATK.mock(
      fflib_ISObjectUnitOfWork.class,
      lenient
    );
    ProductSelector productsMock = (ProductSelector) ATK.mock(
      ProductSelector.class,
      lenient
    );
    PricebookEntrySelector entriesMock = (PricebookEntrySelector) ATK.mock(
      PricebookEntrySelector.class,
      lenient
    );

    ATK.startStubbing();
    ATK.given(productsMock.sObjectType()).willReturn(Product2.SObjectType);
    ATK.given(
        productsMock.selectByProductCode(new Set<String>{ 'BOT-BB-12' }, 1)
      )
      .willReturn(products);
    ATK.given(entriesMock.sObjectType()).willReturn(PricebookEntry.SObjectType);
    ATK.given(
        entriesMock.selectActiveByProductAndPricebook(
          (Set<Id>) ATK.any(Set<Id>.class),
          (Set<Id>) ATK.any(Set<Id>.class)
        )
      )
      .willReturn(
        new List<PricebookEntry>{
          new PricebookEntry(Id = ENTRY_ID, Pricebook2Id = PRICEBOOK_ID)
        }
      );
    ATK.stopStubbing();

    Application.UnitOfWork.setMock(uowMock);
    Application.Selector.setMock(productsMock);
    Application.Selector.setMock(entriesMock);
  }
}
