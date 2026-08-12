# Functional Transaction Ledger (Haskell)

A small, self-contained exercise in functional programming: an **immutable**
transaction ledger that processes a batch of credit/debit transactions using
pure functions, recursion, and explicit error handling — no mutable state,
no exceptions.

This was built to practice core FP concepts that come up in real payment
systems, such as:

- **Immutability** — every transaction produces a *new* ledger; nothing is
  mutated in place.
- **Pure functions** — same input always produces the same output, no
  hidden side effects.
- **Explicit error handling with `Either`** — instead of throwing
  exceptions on insufficient funds or invalid amounts, errors are returned
  as values and collected per-transaction, so one bad transaction in a
  batch doesn't crash the rest.
- **Recursion / folds** — `processTransactions` uses `foldl'` to walk the
  transaction list and thread the ledger state through recursively.
- **Algebraic data types** — `Transaction` and `TxType` model the domain
  precisely using Haskell's type system.

## Project structure

```
Ledger.hs   -- core module: types + pure functions for the ledger
Main.hs     -- demo entry point showing usage with sample transactions
```

## How to run

Requires GHC (the Glasgow Haskell Compiler).

```bash
ghc -o ledger-demo Main.hs Ledger.hs
./ledger-demo
```

### Sample output

```
-- Final balances --
alice: 800.0
bob: 600.0

-- Errors --
Insufficient funds for bob
Invalid credit amount for alice

-- Total value held in ledger --
1400.0
```

## Why this exercise

Built to get hands-on practice with functional programming paradigms
(immutability, pure functions, `Either`-based error handling) that are
core to functional-first backend systems.
