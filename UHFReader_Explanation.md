# UHFReader API Reference

This document provides a comprehensive reference for the UHFReader class used in the EL-UHF-RH03 RFID reader module integration.

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `uhfReader` | `static UHFReader` | Singleton instance of the UHFReader class |
| `reader` | `IUHFReader` | Internal reference to the implementation of the UHF reader interface |
| `onInventoryDataListener` | `OnInventoryDataListener` | Callback for inventory data events |
| `isMoreTag` | `static boolean` | Flag to optimize reading for large numbers of tags (>1000) |

## Methods

### Connection Management

| Method | Parameters | Return Type | Description |
|--------|------------|-------------|-------------|
| `getInstance()` | none | `UHFReader` | Get the singleton instance of UHFReader |
| `connect()` | none | `UHFReaderResult<Boolean>` | Connect to the UHF reader hardware |
| `disConnect()` | none | `UHFReaderResult<Boolean>` | Disconnect from the UHF reader hardware |
| `getConnectState()` | none | `ConnectState` | Get the current connection state (CONNECTED/DISCONNECT) |

### Inventory Operations

| Method | Parameters | Return Type | Description |
|--------|------------|-------------|-------------|
| `startInventory()` | none | `UHFReaderResult<Boolean>` | Start continuous inventory of all tags |
| `startInventory(SelectEntity)` | `selectEntity` - Optional tag filter | `UHFReaderResult<Boolean>` | Start inventory with specified tag filter |
| `stopInventory()` | none | `UHFReaderResult<Boolean>` | Stop the ongoing inventory operation |
| `singleTagInventory()` | none | `UHFReaderResult<UHFTagEntity>` | Read a single tag (not continuous) |
| `singleTagInventory(SelectEntity)` | `selectEntity` - Tag filter | `UHFReaderResult<UHFTagEntity>` | Read a single tag with filter |
| `setIsMoreTag(boolean)` | `moreTag` - Optimization flag | `void` | Set optimization for reading many tags |
| `setOnInventoryDataListener(OnInventoryDataListener)` | `onInventoryDataListener` - Callback | `void` | Set callback for inventory data |

### Tag Memory Operations

| Method | Parameters | Return Type | Description |
|--------|------------|-------------|-------------|
| `read(String, int, int, int, SelectEntity)` | `password` - Access password<br>`membank` - Memory bank (0=Reserved, 1=EPC, 2=TID, 3=User)<br>`address` - Start address (in words)<br>`wordCount` - Data length (in words)<br>`selectEntity` - Optional tag filter | `UHFReaderResult<String>` | Read data from a tag's memory |
| `write(String, int, int, int, String, SelectEntity)` | `password` - Access password<br>`membank` - Memory bank (0=Reserved, 1=EPC, 2=TID, 3=User)<br>`address` - Start address (in words)<br>`wordCount` - Data length (in words)<br>`data` - Data to write<br>`selectEntity` - Optional tag filter | `UHFReaderResult<Boolean>` | Write data to a tag's memory |
| `lock(String, LockMembankEnum, LockActionEnum, SelectEntity)` | `password` - Access password<br>`membankEnum` - Memory bank to lock<br>`actionEnum` - Lock action type<br>`selectEntity` - Optional tag filter | `UHFReaderResult<Boolean>` | Lock a memory bank on a tag |
| `kill(String, SelectEntity)` | `password` - Kill password<br>`selectEntity` - Optional tag filter | `UHFReaderResult<Boolean>` | Permanently disable a tag |

### Reader Configuration

| Method | Parameters | Return Type | Description |
|--------|------------|-------------|-------------|
| `setPower(int)` | `power` - RF power level (5-33) | `UHFReaderResult<Boolean>` | Set the RF power level |
| `getPower()` | none | `UHFReaderResult<Integer>` | Get the current RF power level |
| `setFrequencyRegion(int)` | `region` - Frequency region code | `UHFReaderResult<Boolean>` | Set the frequency region |
| `getFrequencyRegion()` | none | `UHFReaderResult<Integer>` | Get the current frequency region |
| `getTemperature()` | none | `UHFReaderResult<Integer>` | Get the module temperature |
| `getVersions()` | none | `UHFReaderResult<UHFVersionInfo>` | Get firmware and hardware version info |
| `setSession(UHFSession)` | `value` - Session parameter | `UHFReaderResult<Boolean>` | Set the session parameter |
| `getSession()` | none | `UHFReaderResult<UHFSession>` | Get the current session parameter |
| `setDynamicTarget(int)` | `value` - Target value (0=A→B, 1=B→A) | `UHFReaderResult<Boolean>` | Set dynamic inventory target |
| `setStaticTarget(int)` | `value` - Target value (0=A, 1=B) | `UHFReaderResult<Boolean>` | Set static inventory target |
| `getTarget()` | none | `UHFReaderResult<int[]>` | Get the current target settings |
| `setInventoryModeForPower(InventoryModeForPower)` | `InventoryMode` - Inventory mode | `UHFReaderResult<Boolean>` | Set inventory mode for power |
| `setInventoryTid(boolean)` | `flag` - Whether to include TID | `UHFReaderResult<Boolean>` | Set whether to read TID during inventory |
| `getInventoryTidModel()` | none | `UHFReaderResult<Boolean>` | Get current TID inventory setting |
| `setInventorySelectEntity(SelectEntity)` | `selectEntity` - Tag filter | `UHFReaderResult<Boolean>` | Set tag filter for inventory |

### Advanced Configuration

| Method | Parameters | Return Type | Description |
|--------|------------|-------------|-------------|
| `getModuleType()` | none | `UHFReaderResult<String>` | Get the module type |
| `setModuleType(String)` | `moduleType` - Module type | `UHFReaderResult<Boolean>` | Set the module type |
| `setFrequencyPoint(int)` | `point` - Frequency point | `UHFReaderResult<Boolean>` | Set specific frequency point |
| `setRFLink(int)` | `mode` - RF link mode | `UHFReaderResult<Boolean>` | Set RF link mode |
| `setGB(boolean)` | `mode` - GB mode flag | `UHFReaderResult<Boolean>` | Set GB standard mode (China) |

## Usage Notes

1. Always call `connect()` before using other methods
2. Set `onInventoryDataListener` before starting inventory
3. Call `disConnect()` when exiting the application
4. Use `setIsMoreTag(true)` for better performance when reading >1000 tags
5. Memory operations use "word" units (1 word = 2 bytes)
6. All operations that target specific tags can use SelectEntity to filter

## Error Handling

All methods return `UHFReaderResult<T>` which contains:
- `ResultCode` - Success (0) or error code
- `ResultMessage` - Human-readable message
- Result data of type `T`

Always check if operation was successful with `result.getResultCode() == CODE_SUCCESS`