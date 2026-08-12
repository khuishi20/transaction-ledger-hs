module Main where

import Ledger
import qualified Data.Map.Strict as Map

sampleTransactions :: [Transaction]
sampleTransactions =
  [ Transaction "alice" 1000 Credit
  , Transaction "bob"   500  Credit
  , Transaction "alice" 200  Debit
  , Transaction "bob"   700  Debit   -- should fail: insufficient funds
  , Transaction "alice" (-50) Credit -- should fail: invalid amount
  , Transaction "bob"   100  Credit
  ]

main :: IO ()
main = do
  let (finalLedger, errors) = processTransactions emptyLedger sampleTransactions

  putStrLn "-- Final balances --"
  mapM_ (\(acc, bal) -> putStrLn (acc ++ ": " ++ show bal))
        (Map.toList finalLedger)

  putStrLn "\n-- Errors --"
  mapM_ putStrLn errors

  putStrLn "\n-- Total value held in ledger --"
  print (totalLedgerValue finalLedger)
