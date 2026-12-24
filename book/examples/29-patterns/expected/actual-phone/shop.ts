// Generated from the schema shop. Do not edit.

/** How far an order has come. */
export enum OrderState {
  Open = "open",
  Paid = "paid",
  /** Handed to the carrier. */
  Shipped = "shipped",
}

/** Someone who buys. */
export interface Customer {
  id: number;
  fullName: string;
  email: string;
  phoneNumber?: string;
  /** How a letter to the customer begins. */
  greeting?: string;
}

export const customerDefaults: Partial<Customer> = {
  greeting: "Dear \"valued\" customer",
};

/** What a customer ordered on one day. */
export interface PurchaseOrder {
  id: number;
  customerId: number;
  state?: OrderState;
  placedOn: string;
}

export const purchaseOrderDefaults: Partial<PurchaseOrder> = {
  state: OrderState.Open,
};

/** Something the shop sells. */
export interface Article {
  id: number;
  title: string;
  /** The group of the catalogue the article is listed in. */
  group?: string;
  priceCents: number;
}

/** One article of an order. */
export interface OrderLine {
  id: number;
  purchaseOrderId: number;
  articleId: number;
  quantity?: number;
  unitPriceCents: number;
}

export const orderLineDefaults: Partial<OrderLine> = {
  quantity: 1,
};
