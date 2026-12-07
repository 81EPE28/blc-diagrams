> module Main where
>
> import Data.Char (intToDigit)
> import System.Environment (getArgs)
> import System.Exit (ExitCode(ExitSuccess), exitWith)
> import System.IO (hSetBinaryMode, hSetBuffering, stdin, stdout, BufferMode(NoBuffering), withFile, IOMode(WriteMode), hPutStr)
> import System.Process (rawSystem)
> import AIT (uni)
>
> data Config = Config
>   { cfgMode  :: String
>   , cfgLoad  :: IO String
>   , cfgOut   :: Maybe FilePath
>   , cfgScale :: Int
>   }
>
> usage :: String
> usage = unlines
>   [ "Usage: blc-diagram [-e <expr> | <file.lam>] [-m <mode>] [-o <out.png>] [-s <scale>]"
>   , "Modes: diagram | Diagram | boxchar | Boxchar | pbm | Pbm | bin | hex | blc | printlc"
>   ]
>
> normLambda :: String -> String
> normLambda = map (\c -> if c == 'λ' then '\\' else c)
>
> toHex :: String -> String
> toHex = concatMap (\c -> let n = fromEnum c in [intToDigit (n `div` 16), intToDigit (n `mod` 16)])
>
> runMode :: String -> String -> String
> runMode "bin" src = uni "blc" src "" []
> runMode "hex" src = toHex (uni "blc" src "" [])
> runMode m   src = uni m src "" []
>
> parseArgs :: [String] -> Either String Config
> parseArgs args = go args (Config "boxchar" (pure "") Nothing 24)
>   where
>     go [] cfg = Right cfg
>     go ("-m":m:rest) cfg = go rest (cfg { cfgMode = m })
>     go ("--mode":m:rest) cfg = go rest (cfg { cfgMode = m })
>     go ("-e":expr:rest) cfg = go rest (cfg { cfgLoad = pure expr })
>     go ("--expr":expr:rest) cfg = go rest (cfg { cfgLoad = pure expr })
>     go ("-o":out:rest) cfg = go rest (cfg { cfgOut = Just out })
>     go ("--out":out:rest) cfg = go rest (cfg { cfgOut = Just out })
>     go ("-s":sc:rest) cfg = go rest (cfg { cfgScale = read sc })
>     go ("--scale":sc:rest) cfg = go rest (cfg { cfgScale = read sc })
>     go [mode, file] cfg = Right (cfg { cfgMode = mode, cfgLoad = readFile file })
>     go [file] cfg = Right (cfg { cfgLoad = readFile file })
>     go _ _ = Left usage
>
> main :: IO ()
> main = do
>   hSetBinaryMode stdin True
>   hSetBuffering stdout NoBuffering
>   args <- getArgs
>   case parseArgs args of
>     Left msg -> putStr msg
>     Right cfg -> do
>       src <- normLambda <$> cfgLoad cfg
>       case cfgOut cfg of
>         Nothing -> putStr (runMode (cfgMode cfg) src)
>         Just pngPath -> do
>           let pbmPath = "/tmp/blc-diagram-out.pbm"
>           withFile pbmPath WriteMode (\h -> hPutStr h (uni "pbm" src "" []))
>           rc <- rawSystem "blc-png" ["-s", show (cfgScale cfg), pbmPath, pngPath]
>           case rc of
>             ExitSuccess -> putStrLn ("generated at this location: " ++ pngPath)
>             _ -> exitWith rc
