{-|
Module      : Ledger
Description : A small functional-programming exercise: an immutable,
              pure-function transaction ledger with balance validation,
              similar in spirit to how payment systems reason about
              transaction state without mutation.

This module deliberately avoids mutable state. Every function takes
a ledger (or account map) and returns a *new* one, demonstrating:
  * pure functions (no side effects, same input -> same output)
  * immutability (old ledgers are never modified, only new ones built)
  * recursion (processTransactions walks the list recursively)
  * higher-order functions (foldl', map, filter)
  * algebraic data types (Transaction, TxResult)
  * Either for explicit, composable error handling instead of exceptions
-}
module Ledger
  ( Transaction(..)
  , TxType(..)
  , Balance
  , Ledger
  , emptyLedger
  , applyTransaction
  , processTransactions
  , balanceOf
  , totalLedgerValue
  , failedTransactions
  ) where

import qualified Data.Map.Strict as Map
import           Data.Map.Strict (Map)
import           Data.List       (foldl')

-- | The type of a transaction.
data TxType
  = Credit
  | Debit
  deriving (Show, Eq)

-- | A single transaction: which account, how much, and what kind.
data Transaction = Transaction
  { txAccount :: String
  , txAmount  :: Double
  , txType    :: TxType
  } deriving (Show, Eq)

-- | An account balance.
type Balance = Double

-- | The ledger is simply an immutable map from account id to balance.
type Ledger = Map String Balance

-- | Start with no accounts.
emptyLedger :: Ledger
emptyLedger = Map.empty

-- | Apply a single transaction to a ledger, returning either an error
-- (e.g. insufficient funds) or the new ledger. Never mutates the input.
applyTransaction :: Ledger -> Transaction -> Either String Ledger
applyTransaction ledger (Transaction acc amt Credit)
  | amt <= 0  = Left ("Invalid credit amount for " ++ acc)
  | otherwise = Right (Map.insertWith (+) acc amt ledger)
applyTransaction ledger (Transaction acc amt Debit)
  | amt <= 0                     = Left ("Invalid debit amount for " ++ acc)
  | currentBalance < amt         = Left ("Insufficient funds for " ++ acc)
  | otherwise                    = Right (Map.insert acc (currentBalance - amt) ledger)
  where
    currentBalance = Map.findWithDefault 0 acc ledger

-- | Fold a list of transactions over a ledger. Failed transactions are
-- collected as errors rather than crashing the whole batch, mirroring
-- how a real payment pipeline should isolate failures per transaction.
processTransactions :: Ledger -> [Transaction] -> (Ledger, [String])
processTransactions startLedger txs =
  foldl' step (startLedger, []) txs
  where
    step (ledger, errs) tx =
      case applyTransaction ledger tx of
        Right newLedger -> (newLedger, errs)
        Left err        -> (ledger, errs ++ [err])

-- | Look up a single account's balance.
balanceOf :: Ledger -> String -> Balance
balanceOf ledger acc = Map.findWithDefault 0 acc ledger

-- | Sum of all balances currently held in the ledger.
totalLedgerValue :: Ledger -> Double
totalLedgerValue = Map.foldr (+) 0

-- | Convenience: run transactions and return only the errors.
failedTransactions :: Ledger -> [Transaction] -> [String]
failedTransactions ledger = snd . processTransactions ledger
