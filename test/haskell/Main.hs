module Main where

import Control.Exception (IOException, try)
import qualified Data.ByteString as ByteString
import qualified Data.Text as Text
import Data.Text.Encoding (decodeUtf8')
import Json (jsonValue, runParser, ws)
import System.Environment (getArgs)
import System.Exit (ExitCode (ExitFailure), exitFailure, exitWith)
import System.IO (hPutStrLn, stderr)

main :: IO ()
main = do
  args <- getArgs

  input <- try $ case args of
    (path:_) -> ByteString.readFile path
    []       -> ByteString.getContents

  case input of
    Left err -> do
      hPutStrLn stderr (show (err :: IOException))
      exitWith (ExitFailure 2)
    Right bytes -> case decodeUtf8' bytes of
      Left _ -> parseError
      Right source ->
        case runParser (ws *> jsonValue <* ws) (Text.unpack source) of
          Just ([], json) -> print json
          _ -> parseError

parseError :: IO a
parseError = do
  hPutStrLn stderr "Parse error"
  exitFailure
