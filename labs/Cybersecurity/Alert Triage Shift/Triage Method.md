# Triage Method

Use these steps, in this order, on **every** alert or group of alerts. A fixed routine is what keeps you steady when the queue is long.

## The eight questions

| # | Question | Where to look |
|---|---|---|
| 1 | **What fired?** | Rule ID, level and description. Write down the exact ID your SIEM shows |
| 2 | **Who, what, where, when?** | Agent (machine), user, source address, timestamps. First and last event |
| 3 | **Is it a single event or a pattern?** | How many in what time? One typo is not a brute-force attempt, twelve in ten seconds is |
| 4 | **Is it on the change calendar?** | Same machine, same action, same person, same day. If not listed, it was not approved |
| 5 | **Does the actor make sense?** | Is this user normally doing this, on this machine, at this hour? Who *performed* it, not just who it affected |
| 6 | **What happened just before and after?** | Widen the time range on the same agent, and look at the *other* machines too |
| 7 | **Verdict** | See below |
| 8 | **Action and ticket** | Close, monitor, or escalate. Write it down |

## Three verdicts

| Verdict | Meaning | Typical action |
|---|---|---|
| **Attack / suspicious (escalate)** | Hostile or unexplained activity that needs a responder | Escalate with evidence; contain if you are authorised |
| **Expected (authorised)** | Real event, matches an approved change | Close, link the change ID |
| **False alarm / mistake** | Harmless: a typo, a rule that is too sensitive, a person making an error | Close with the reason; note if the rule should be tuned |

"I do not know" is allowed as a *temporary* verdict, but then the ticket must say **exactly what you would check next and who could answer it**.

## Two habits that matter

1. **Evidence before opinion.** Every verdict needs at least two facts you can point to (a log field, a timestamp, a calendar entry).
2. **Look sideways.** One machine's quiet event can be the second half of another machine's story. Always check the other machines at the same time.

## Severity, simply

| | Meaning |
|---|---|
| **Low** | No action needed beyond closing |
| **Medium** | Someone should look today |
| **High** | A responder should look now |
| **Critical** | Active compromise or data loss likely |

Pick the severity from **what could be lost if you are wrong**, not from the SIEM's rule level alone.
