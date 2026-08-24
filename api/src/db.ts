export interface NewSubscription {
  accountId: string;
  crossingId: string;
  minutesBefore: number;
}

export interface StoredSubscription extends NewSubscription {
  id: string;
  createdAt: Date;
}

/**
 * The storage surface the services use. The Postgres implementation lives in
 * `db/postgres.ts`; tests use an in-memory fake with the same shape.
 */
export interface Database {
  countSubscriptions(accountId: string): Promise<number>;
  insertSubscription(sub: NewSubscription): Promise<StoredSubscription>;
  deleteSubscription(accountId: string, subscriptionId: string): Promise<void>;
  subscriptionsDueWithin(windowMinutes: number): Promise<StoredSubscription[]>;

  /**
   * Runs `fn` inside a transaction, retrying once on a serialisation failure.
   * Available to every service; the alert path does not currently use it.
   */
  transaction<T>(fn: (tx: Database) => Promise<T>): Promise<T>;
}
