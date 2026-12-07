module Main where

import Control.Monad (unless)
import System.Environment (getArgs)
import System.IO (BufferMode(NoBuffering), hFlush, hIsEOF, hSetBinaryMode, hSetBuffering, stdin, stdout)
import Cli (InputSource(..), Options(..), parseOptions, usageText)
import Render (renderOutput, renderPng)

runRepl :: String -> IO ()
runRepl mode = do
  putStrLn ("BLC interactive mode (" ++ mode ++ "). Enter a lambda term, :mode <m>, or :quit.")
  loop mode
  where
    loop curMode = do
      putStr "λ> "
      hFlush stdout
      eof <- hIsEOF stdin
      unless eof $ do
        line <- getLine
        case words line of
          [] -> loop curMode
          [":quit"] -> pure ()
          [":q"] -> pure ()
          [":mode", m] -> loop m
          _ -> do
            let out = renderOutput curMode line
            putStr out
            unless (not (null out) && last out == '\n') (putStrLn "")
            loop curMode

main :: IO ()
main = do
  hSetBinaryMode stdin True
  hSetBuffering stdout NoBuffering
  args <- getArgs
  case parseOptions args of
    Left msg -> putStr msg
    Right opts -> case optSource opts of
      ReplInput -> runRepl (optMode opts)
      ExprInput expr -> dispatch opts expr
      FileInput path -> readFile path >>= dispatch opts
      StdinInput -> getContents >>= dispatch opts
  where
    dispatch opts src = case optOutPng opts of
      Just pngPath -> renderPng (optScale opts) pngPath src
      Nothing -> do
        let out = renderOutput (optMode opts) src
        putStr out
        unless (null out || last out == '\n') (putStrLn "")
