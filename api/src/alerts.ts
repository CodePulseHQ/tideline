import type { Database } from "./db";

/**
 * Crossing alerts.
 *
 * A walker subscribes to a causeway and we push them a warning before the tide
 * closes it.
 */

export interface Subscription {
  id: string;
  accountId: string;
  crossingId: string;
  minutesBefore: number;
  createdAt: Date;
}

export class AlertService {
  constructor(private readonly db: Database) {}

  /** Subscribe an account to closure warnings for one crossing. */
  async subscribe(
    accountId: string,
    crossingId: string,
    minutesBefore = 45,
  ): Promise<Subscription> {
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
