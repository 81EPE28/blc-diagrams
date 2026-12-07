> module Main where
>
> import System.Environment (getArgs)
> import System.IO (hSetBinaryMode, hSetBuffering, stdin, stdout, BufferMode(NoBuffering))
> import AIT (uni)
>
> usage :: String
> usage = unlines
>   [ "Usage: blc-diagram [-e <expr> | <file.lam>] [-m <mode>]"
>   , "       blc-diagram <mode> <file.lam>"
>   , "Modes: diagram | Diagram | boxchar | Boxchar | pbm | Pbm | bin | hex | blc | printlc"
>   ]
>
> parseArgs :: [String] -> Either String (String, IO String)
> parseArgs args = go args "boxchar" Nothing
>   where
>     go [] mode Nothing = Left usage
>     go [] mode (Just loadSrc) = Right (mode, loadSrc)
>     go ("-m":m:rest) _ srcAct = go rest m srcAct
>     go ("--mode":m:rest) _ srcAct = go rest m srcAct
>     go ("-e":expr:rest) mode _ = go rest mode (Just (pure expr))
>     go ("--expr":expr:rest) mode _ = go rest mode (Just (pure expr))
>     go [mode, file] _ Nothing = Right (mode, readFile file)
>     go [file] mode Nothing = Right (mode, readFile file)
>     go _ _ _ = Left usage
>
> main :: IO ()
> main = do
>   hSetBinaryMode stdin True
>   hSetBuffering stdout NoBuffering
>   args <- getArgs
>   case parseArgs args of
>     Left msg -> putStr msg
>     Right (mode, loadSrc) -> do
>       src <- loadSrc
>       putStr (uni mode src "" [])
