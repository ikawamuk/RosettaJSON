module Main where

data JsonValue = JsonNull
               | JsonBool Bool
               | JsonNumber Integer -- NOTE: floart will be supported later
               | JsonString String
               | JsonArray [JsonValue]
               | JsonObject [(String, JsonValue)]
               deriving (Show, Eq)

-- NOTE: no proper error reporting
newtype Parser a = Parser { runParser :: String -> Maybe (String, a) }

charP :: Char -> Parser Char
charP x = Parser $ \input ->
          case input of
            y:ys
              | y == x -> Just (ys, x)
            _ -> Nothing

stringP :: String -> Parser String
stringP input = sequenceA . Map charP

jsonNull :: Parser JsonValue
jsonNull = undefined

jsonValue :: Parser JsonValue
jsonValue = undefined

main :: IO()
main = undefined


