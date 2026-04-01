import nltk
from zipfile import BadZipFile

try:
	nltk.data.find('tokenizers/punkt_tab')
except (BadZipFile, LookupError) as e:
	print("Downloading punkt_tab!")
	print("Got exception: {e} so Downloading punkt_tab!")
	nltk.download('punkt_tab')
except Exception as e:
      # handle all other exceptions
      print(f"Unexpected error: {e} so not downloading punkt_tab")
      raise e
