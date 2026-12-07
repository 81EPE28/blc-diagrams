module Cli
  ( InputSource(..)
  , Options(..)
  , parseOptions
  , usageText
  ) where

data InputSource
  = ExprInput String
  | FileInput FilePath
  | StdinInput
  | ReplInput

data Options = Options
  { optMode   :: String
  , optSource :: InputSource
  , optOutPng :: Maybe FilePath
  , optScale  :: Int
  }

usageText :: String
usageText = unlines
  [ "blc - Binary Lambda Calculus diagram and encoding tool"
  , ""
  , "Usage:"
  , "  blc '<lambda-expr>' [-m <mode>] [-o <file.png>] [-s <scale>]"
  , "  blc -f <file.lam>   [-m <mode>] [-o <file.png>] [-s <scale>]"
  , "  blc -i | --repl     [-m <mode>]"
  , "  echo '\\x.x' | blc   [-m <mode>]"
  , ""
  , "Modes: boxchar | Boxchar | diagram | Diagram | pbm | Pbm | bin | hex | blc | printlc"
  ]

parseOptions :: [String] -> Either String Options
parseOptions [] = Right (Options "boxchar" StdinInput Nothing 24)
parseOptions args = go args (Options "boxchar" StdinInput Nothing 24) False
  where
    go [] opts _ = Right opts
    go ("-h":_) _ _ = Left usageText
    go ("--help":_) _ _ = Left usageText
    go ("-i":rest) opts _ = go rest (opts { optSource = ReplInput }) True
    go ("--repl":rest) opts _ = go rest (opts { optSource = ReplInput }) True
    go ("-m":m:rest) opts hasSrc = go rest (opts { optMode = m }) hasSrc
    go ("--mode":m:rest) opts hasSrc = go rest (opts { optMode = m }) hasSrc
    go ("-f":path:rest) opts _ = go rest (opts { optSource = FileInput path }) True
    go ("--file":path:rest) opts _ = go rest (opts { optSource = FileInput path }) True
    go ("-e":expr:rest) opts _ = go rest (opts { optSource = ExprInput expr }) True
    go ("--expr":expr:rest) opts _ = go rest (opts { optSource = ExprInput expr }) True
    go ("-o":png:rest) opts hasSrc = go rest (opts { optOutPng = Just png }) hasSrc
    go ("--out":png:rest) opts hasSrc = go rest (opts { optOutPng = Just png }) hasSrc
    go ("-s":sc:rest) opts hasSrc =
      case reads sc of
        [(n, "")] | n > 0 -> go rest (opts { optScale = n }) hasSrc
        _ -> Left ("Invalid scale: " ++ sc ++ "\n")
    go ("--scale":sc:rest) opts hasSrc = go ("-s":sc:rest) opts hasSrc
    go (arg:rest) opts False
      | take 1 arg /= "-" = go rest (opts { optSource = ExprInput arg }) True
    go (bad:_) _ _ = Left ("Unknown argument: " ++ bad ++ "\n\n" ++ usageText)
