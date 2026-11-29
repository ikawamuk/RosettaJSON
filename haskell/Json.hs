
module Json where
import Control.Applicative
import Data.Char (isSpace, isDigit)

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

-- sub parser

charP :: Char -> Parser Char
charP x = Parser $ \input ->
          case input of
            y:ys
              | y == x -> Just (ys, x)
            _ -> Nothing

stringP :: String -> Parser String
stringP = sequenceA . map charP

spanP :: (Char -> Bool) -> Parser String
spanP f = Parser $ \input ->
  let (token, rest) = span f input
  in Just (rest, token)

notNull :: Parser [a] -> Parser [a]
notNull (Parser p) = Parser $ \input ->
  p input >>= \(rest, xs) ->
    if null xs
      then Nothing
      else Just (rest, xs)

stringLiteral :: Parser String
stringLiteral =
  charP '"' *> spanP (/= '"') <* charP '"'

ws :: Parser String
ws = spanP isSpace

sepBy :: Parser a -> Parser b -> Parser [b]
sepBy sep element =
      (:) <$> element <*> many (sep *> element)
  <|> pure []

pairP :: Parser (String, JsonValue)
pairP =
  (,) <$> stringLiteral
      <*> (ws *> charP ':' *> ws *> jsonValue)

parseFile :: FilePath -> Parser a -> IO (Maybe a)
parseFile path parser = do
  input <- readFile path
  return (snd <$> runParser parser input)

-- JsonParser

jsonNull :: Parser JsonValue
jsonNull = JsonNull <$ stringP "null"

jsonBool :: Parser JsonValue
jsonBool = (JsonBool True  <$ stringP "true") <|> (JsonBool False <$ stringP "false")

jsonNumber :: Parser JsonValue
jsonNumber =
  JsonNumber . read <$> notNull (spanP isDigit)

jsonString :: Parser JsonValue
jsonString = JsonString <$> stringLiteral

jsonArray :: Parser JsonValue
jsonArray =
  JsonArray <$> (
    charP '['
    *> ws
    *> sepBy (ws *> charP ',' <* ws) jsonValue
    <* ws
    <* charP ']'
  )

jsonObject :: Parser JsonValue
jsonObject =
  JsonObject <$> (
    charP '{'
    *> ws
    *> sepBy (ws *> charP ',' <* ws) pairP
    <* ws
    <* charP '}'
  )

jsonValue :: Parser JsonValue
jsonValue = jsonNull
        <|> jsonBool
        <|> jsonNumber
        <|> jsonString
        <|> jsonArray
        <|> jsonObject
