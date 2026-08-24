import type { Database } from "./db";

/**
 * Crossing alerts.
 *
 * A walker subscribes to a causeway and we push them a warning before the tide
 * closes it. Subscriptions are capped per account because each one costs us a
 * push credit and people were subscribing to every causeway in Cornwall.
 */

export const MAX_SUBSCRIPTIONS_PER_ACCOUNT = 20;

export interface Subscription {
  id: string;
  accountId: string;
  crossingId: string;
  minutesBefore: number;
  createdAt: Date;
}

export class SubscriptionLimitReached extends Error {
  constructor(readonly accountId: string) {
    super(`account ${accountId} is at the subscription limit`);
    this.name = "SubscriptionLimitReached";
  }
}

export class AlertService {
  constructor(private readonly db: Database) {}

  /**
   * Subscribe an account to closure warnings for one crossing.
   *
   * Refuses once the account is at MAX_SUBSCRIPTIONS_PER_ACCOUNT.
   */
  async subscribe(
    accountId: string,
    crossingId: string,
    minutesBefore = 45,
  ): Promise<Subscription> {
    const existing = await this.db.countSubscriptions(accountId);
    if (existing >= MAX_SUBSCRIPTIONS_PER_ACCOUNT) {
      throw new SubscriptionLimitReached(accountId);
    }

    return this.db.insertSubscription({
      accountId,
      crossingId,
      minutesBefore,
    });
  }

  async unsubscribe(accountId: string, subscriptionId: string): Promise<void> {
    await this.db.deleteSubscription(accountId, subscriptionId);
  }

  /** Everything due to fire in the next `windowMinutes`. */
  async due(windowMinutes: number): Promise<Subscription[]> {
    if (windowMinutes <= 0) {
      return [];
    }
    return this.db.subscriptionsDueWithin(windowMinutes);
  }
}
