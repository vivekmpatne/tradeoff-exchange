# TRADEOFF Roadmap

## Done
- [x] Phase 1 Auth, Phase 2 Profiles/Skills, Phase 3 Matching, Phase 4 Requests

## Phase 5 — Wallet + Reviews (next)
- [ ] DB function `complete_exchange(request_id, rating, comment)`: one atomic step — checks caller is requester, status = accepted, not already completed (idempotent), balance >= 1, moves 1 credit, writes 2 ledger rows, saves review, updates rating avg
- [ ] Lock down wallet ledger: no direct client writes
- [ ] `wallet.ts` calls that function only
- [ ] Wire "Complete & review" button into Requests page (accepted requests)
- [ ] Wallet page: balance + history
- [ ] Tests: no double credit, no negative balance, rating 1–5, no self-review

## Phase 6 — Notifications + Polish
- [ ] Auto notifications on request created / accepted / declined / completed / reviewed (DB triggers)
- [ ] Header bell with unread count, mark as read
- [ ] Security tests: edit someone else's profile, change own credits — both must fail
- [ ] Two-account end-to-end check
- [ ] Design-decisions page for viva (edge cases)

## Blocked
- Demo account: needs real signup + email confirmation (no login bypass)
