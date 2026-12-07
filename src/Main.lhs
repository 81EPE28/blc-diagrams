> module Main where
>
> import System.Environment (getArgs)
> import System.IO (hSetBinaryMode, hSetBuffering, stdin, stdout, BufferMode(NoBuffering))
> import AIT (uni)
>
> usage :: String
> usage = "Usage: blc-diagram <diagram|Diagram|boxchar|Boxchar|pbm|Pbm> <file.lam>\n"
>
> main :: IO ()
> main = do
>   hSetBinaryMode stdin True
>   hSetBuffering stdout NoBuffering
>   args <- getArgs
>   case args of
>     [mode, lamFile] -> do
>       src <- readFile lamFile
>       putStr (uni mode src "" [])
>     _ -> putStr usage
