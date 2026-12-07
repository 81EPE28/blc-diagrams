module Render
  ( normalizeLambda
  , renderOutput
  , renderPng
  ) where

import Data.Char (intToDigit)
import System.Environment (getExecutablePath)
import System.Exit (ExitCode(ExitSuccess), exitWith)
import System.IO (IOMode(WriteMode), hPutStr, withFile)
import System.Process (rawSystem)
import AIT (uni)

normalizeLambda :: String -> String
normalizeLambda = map (\c -> if c == 'λ' then '\\' else c)

bitsToHex :: String -> String
bitsToHex [] = []
bitsToHex bs =
  let (byteBits, _) = splitAt 8 (take 8 (bs ++ repeat '0'))
      val = foldl (\acc b -> acc * 2 + if b == '1' then 1 else 0) 0 byteBits
  in [intToDigit (val `div` 16), intToDigit (val `mod` 16)] ++ bitsToHex (drop 8 bs)

renderOutput :: String -> String -> String
renderOutput mode rawSrc =
  let src = normalizeLambda rawSrc
  in case mode of
       "bin" -> uni "blc" src "" []
       "hex" -> bitsToHex (filter (`elem` "01") (uni "blc" src "" []))
       _     -> uni mode src "" []

resolvePngHelper :: IO FilePath
resolvePngHelper = do
  exe <- getExecutablePath
  let dir = reverse . dropWhile (/= '/') . reverse $ exe
  pure (if null dir then "blc-png" else dir ++ "blc-png")

renderPng :: Int -> FilePath -> String -> IO ()
renderPng scale pngPath rawSrc = do
  let src = normalizeLambda rawSrc
      pbmPath = "/tmp/blc-render.pbm"
  withFile pbmPath WriteMode (`hPutStr` uni "pbm" src "" [])
  pngBin <- resolvePngHelper
  rc <- rawSystem pngBin ["-s", show scale, pbmPath, pngPath]
  case rc of
    ExitSuccess -> putStrLn ("Generated PNG: " ++ pngPath)
    _           -> exitWith rc
