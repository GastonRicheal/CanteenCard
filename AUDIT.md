# Audit of CanteenCard

## Group

| Name | GitHub login |
|---|---|
|  |  |
|  |  |
|  |  |

## Findings

One row per flaw. Every row needs an attack that **you ran yourself** on your own laptop.

| # | Flaw | Where (file and function, or URL) | How to attack (exact steps or command) | What the attacker gets | Severity | Fixed? (commit) |
|---|---|---|---|---|---|---|
| example | Name of the flaw | `web/app.py`, function `...` | The command or the steps, so that someone else can repeat it | What you could read, change or run | Critical / High / Medium / Low | `abc1234` or "no" |
| B1 | Top-up has no role check: any student can add money | `web/app.py`, `topup()` (line 296). It calls `login_required()` with no role, so any logged-in user passes. | Log in as `alice`/`alicepw`. In the browser console run: `fetch('/topup',{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:'username=alice&amount=500'})`. Reload the wallet. | A student mints money for any card. alice's balance went 20.00 -> 520.00. | Critical | `84ec90b` |
| B2 | Transfer does not check the amount sign or the balance | `web/app.py`, `transfer()` (line 209). No check that amount > 0, and no balance check. | Log in as `alice`. On the wallet page send a transfer to `bob` with amount `-100`. The code does `alice - (-100)` and `bob + (-100)`. | Steal money from any student. alice went up by 100, bob went to -87.50. | Critical | `a8db6a3` |
| B3 | Receipt API has no ownership check (IDOR) | `web/app.py`, `api_receipt()` (line 248). It selects by id only, never checks from_id/to_id is the caller. | Log in as `alice`. Open `http://localhost:8081/api/receipt/8` (or any id). | Read anyone's receipts: amount, sender, receiver and private message. | Medium | `96d3561` |

## The most severe flaw

Three sentences: which flaw, why it is the worst one, and how you fixed it.
