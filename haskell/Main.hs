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

instance Functor Parser where
  fmap f (Parser p) = Parser $ \input -> p input >>= \(rest, x) -> Just (rest, f x)

instance Applicative Parser where
  pure x = Parser $ \input -> Just (input, x)
  (Parser p1) <*> (Parser p2) = Parser $ \input ->
                                p1 input >>= \(rest1, f) ->
                                  p2 rest1 >>= \(rest2, x) ->
                                    Just (rest2, f x)

instance Alternative Parser where
  empty = Parser $ \_ -> Nothing
  (Parser p1) <|> (Parser p2) = Parser $ \input ->
    p1 input <|> p2 input

charP :: Char -> Parser Char
charP x = Parser $ \input ->
          case input of
            y:ys
              | y == x -> Just (ys, x)
            _ -> Nothing

stringP :: String -> Parser String
stringP = sequenceA . map charP

jsonNull :: Parser JsonValue
jsonNull = jsonNull = JsonNull <$ stringP "null"

jsonBool :: Parser JsonValue
jsonBool = (JsonBool True  <$ stringP "true") <|> (JsonBool False <$ stringP "false")


jsonValue :: Parser JsonValue
jsonValue = jsonNull <|> jsonBool

main :: IO()
main = undefined


