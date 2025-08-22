#!/bin/bash

# Script to regenerate Pigeon API code for UHF RH03 Reader

echo "Regenerating Pigeon API code..."
dart run pigeon --input pigeons/reader.dart

if [ $? -eq 0 ]; then
  echo "✅ Pigeon code generation completed successfully!"
  echo "The setIsMoreTag method has been added to the API."
  echo "You can now uncomment the reader.setIsMoreTag calls in the code."
  
  # Update the native implementation
  echo ""
  echo "IMPORTANT: Don't forget to implement the native method on the Android/iOS side."
  echo "For Android, add this to your UHFReaderPlugin.java or equivalent class:"
  echo ""
  echo "@Override"
  echo "public void setIsMoreTag(Boolean isMoreTag, Result<Boolean> result) {"
  echo "    try {"
  echo "        // Call the native method to set the optimization flag"
  echo "        UHFReader.getInstance().setIsMoreTag(isMoreTag);"
  echo "        result.success(true);"
  echo "    } catch (Exception e) {"
  echo "        result.success(false);"
  echo "    }"
  echo "}"
else
  echo "❌ Error during Pigeon code generation. Please check the error messages above."
fi
