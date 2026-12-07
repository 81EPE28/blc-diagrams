> import System.Environment (getArgs)
> import System.IO
> import AIT

> main :: IO ()
> main = do
>   hSetBinaryMode stdin True
>   hSetBuffering stdout NoBuffering
>   args <- getArgs
>   case args of
>     [mode, lamFile] -> do
>       src <- readFile lamFile
>       putStr (uni mode src "" [])
>     _ -> putStrLn "Usage: blc-diagram <diagram|Diagram|boxchar|Boxchar|pbm|Pbm> <file.lam>"
