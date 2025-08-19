# Implementation Guide for Native API Functions

This guide explains how to implement the native API functions for the EL-UHF-RH03 reader in the Android platform side.

## Background

The Flutter app is using the Pigeon package to define a communication bridge between Flutter and the native platform (Android). The Pigeon API definitions are in the `pigeons/reader.dart` file, but not all methods are implemented on the native side yet.

## Current Implementation Status

Currently, only basic functions are implemented:
- `init()` - Initialize the reader
- `getPower()` - Get the current power setting
- `setPower()` - Set the power level
- `startInventory()` - Start scanning for tags
- `stopInventory()` - Stop scanning for tags
- `dispose()` - Release resources

## Pending Implementation

The following methods are defined in the Pigeon API but not implemented in the native code:

1. **Read Tag Memory**
   ```java
   @Override
   public void readTag(String password, Long memBank, Long address, Long wordCount, String targetEpc, Result<TagMemoryResult> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       byte[] passwordBytes = HexUtils.hexStringToByteArray(password);
       byte[] epcBytes = targetEpc != null ? HexUtils.hexStringToByteArray(targetEpc) : null;
       
       int status = mUHFReader.readData(
         passwordBytes,
         memBank.intValue(),
         address.intValue(),
         wordCount.intValue(),
         epcBytes
       );
       
       TagMemoryResult response = new TagMemoryResult();
       if (status == 0) {
         String data = HexUtils.byteArrayToHexString(mUHFReader.getReadData());
         response.setData(data);
         response.setSuccess(true);
       } else {
         response.setSuccess(false);
         response.setErrorMessage("Error code: " + status);
       }
       
       result.success(response);
     } catch (Exception e) {
       TagMemoryResult errorResult = new TagMemoryResult();
       errorResult.setSuccess(false);
       errorResult.setErrorMessage(e.getMessage());
       result.success(errorResult);
     }
   }
   ```

2. **Write Tag Memory**
   ```java
   @Override
   public void writeTag(String password, Long memBank, Long address, Long wordCount, String data, String targetEpc, Result<Boolean> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       byte[] passwordBytes = HexUtils.hexStringToByteArray(password);
       byte[] dataBytes = HexUtils.hexStringToByteArray(data);
       byte[] epcBytes = targetEpc != null ? HexUtils.hexStringToByteArray(targetEpc) : null;
       
       int status = mUHFReader.writeData(
         passwordBytes,
         memBank.intValue(),
         address.intValue(),
         wordCount.intValue(),
         dataBytes,
         epcBytes
       );
       
       result.success(status == 0);
     } catch (Exception e) {
       result.success(false);
     }
   }
   ```

3. **Lock Tag**
   ```java
   @Override
   public void lockTag(String password, Long memBank, Long lockAction, String targetEpc, Result<Boolean> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       byte[] passwordBytes = HexUtils.hexStringToByteArray(password);
       byte[] epcBytes = targetEpc != null ? HexUtils.hexStringToByteArray(targetEpc) : null;
       
       int status = mUHFReader.lockTag(
         passwordBytes,
         memBank.intValue(),
         lockAction.intValue(),
         epcBytes
       );
       
       result.success(status == 0);
     } catch (Exception e) {
       result.success(false);
     }
   }
   ```

4. **Kill Tag**
   ```java
   @Override
   public void killTag(String password, String targetEpc, Result<Boolean> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       byte[] passwordBytes = HexUtils.hexStringToByteArray(password);
       byte[] epcBytes = targetEpc != null ? HexUtils.hexStringToByteArray(targetEpc) : null;
       
       int status = mUHFReader.killTag(
         passwordBytes,
         epcBytes
       );
       
       result.success(status == 0);
     } catch (Exception e) {
       result.success(false);
     }
   }
   ```

5. **Get Temperature**
   ```java
   @Override
   public void getTemperature(Result<Long> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       int temperature = mUHFReader.getTemperature();
       result.success((long) temperature);
     } catch (Exception e) {
       result.success(null);
     }
   }
   ```

6. **Get Frequency Region**
   ```java
   @Override
   public void getFrequencyRegion(Result<Long> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       int region = mUHFReader.getFrequencyRegion();
       result.success((long) region);
     } catch (Exception e) {
       result.success(null);
     }
   }
   ```

7. **Set Frequency Region**
   ```java
   @Override
   public void setFrequencyRegion(Long region, Result<Boolean> result) {
     // TODO: Implement using UHFReader API
     
     // Example implementation using native SDK
     try {
       int status = mUHFReader.setFrequencyRegion(region.intValue());
       result.success(status == 0);
     } catch (Exception e) {
       result.success(false);
     }
   }
   ```

## How to Implement

1. Locate the Android implementation file (likely named `Reader.java` in the Android project)
2. Add the missing method implementations using the EL-UHF-RH03 SDK documentation and the examples above
3. Test each function individually with the updated Flutter app

## Notes on Memory Bank Enums

For the memory bank parameter in read/write operations, use these values:
- 0: Reserved memory (contains kill and access passwords)
- 1: EPC memory (contains EPC data)
- 2: TID memory (contains tag identifier information)
- 3: User memory (available for custom data)

## Notes on Lock Actions

For the lockAction parameter in the lockTag function, use these values:
- 0: Unlock
- 1: Lock
- 2: Permanent lock
- 3: Permanent unlock

## Helpful Utilities

Add a HexUtils class to your project to convert between hex strings and byte arrays:

```java
public class HexUtils {
    public static byte[] hexStringToByteArray(String s) {
        if (s == null) return null;
        int len = s.length();
        byte[] data = new byte[len / 2];
        for (int i = 0; i < len; i += 2) {
            data[i / 2] = (byte) ((Character.digit(s.charAt(i), 16) << 4)
                    + Character.digit(s.charAt(i+1), 16));
        }
        return data;
    }
    
    public static String byteArrayToHexString(byte[] bytes) {
        if (bytes == null) return null;
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02X", b));
        }
        return sb.toString();
    }
}
```
