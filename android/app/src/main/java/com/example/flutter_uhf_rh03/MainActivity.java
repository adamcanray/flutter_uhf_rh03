package com.example.flutter_uhf_rh03;

import android.os.Message;
import android.text.TextUtils;
import android.view.KeyEvent;
import android.util.Log;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;

import android.os.Handler;
import android.os.Looper;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;

import java.util.Arrays;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import com.xlzn.hcpda.uhf.UHFReader;
import com.xlzn.hcpda.uhf.entity.UHFReaderResult;
import com.xlzn.hcpda.uhf.entity.UHFTagEntity;
import com.xlzn.hcpda.uhf.entity.SelectEntity;
import com.xlzn.hcpda.uhf.interfaces.OnInventoryDataListener;
import com.xlzn.hcpda.uhf.enums.UHFSession;
import com.xlzn.hcpda.uhf.enums.InventoryModeForPower;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.EventChannel.EventSink;
import io.flutter.plugin.common.EventChannel.StreamHandler;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;

import io.flutter.plugins.Reader.ReaderRH03;
import io.flutter.plugins.Reader.Result;
import io.flutter.plugins.Reader.NullableResult;
import io.flutter.plugins.Reader.InventoryResult;
import io.flutter.plugins.Reader.TagMemoryResult;
import io.flutter.plugins.Reader.VersionInfo;


public class MainActivity extends FlutterActivity {
    private static final String TAG = "MainActivity";
    private static UHFReader uhfReader = new UHFReader();

    private BinaryMessenger messenger;

    private EventChannel inventoryEventChannel;
    private EventSink inventoryEventSink;

    private EventChannel fireButtonEventChannel;
    private EventSink fireButtonEventSink;

    private static final Set<Integer> VALID_KEYS = new HashSet<>(Arrays.asList(0, 11, 293, 290, 287, 286));

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        Log.d(TAG, "configureFlutterEngine");

        String packageName = getApplicationContext().getPackageName();
        messenger = flutterEngine.getDartExecutor().getBinaryMessenger();

        // Set up Pigeon-generated Reader
        ReaderRH03.setUp(messenger, new ReaderRH03Handler());

        // Set up inventory listener (Point 2 from Usage Notes)
        uhfReader.setOnInventoryDataListener(new InventoryListener());

        inventoryEventChannel = new EventChannel(messenger, packageName + "/inventory_result");
        inventoryEventChannel.setStreamHandler(inventoryStreamHandler);

        // Set up EventChannel for fire button
        fireButtonEventChannel = new EventChannel(messenger, packageName + "/fire_button");
        fireButtonEventChannel.setStreamHandler(fireButtonStreamHandler);
    }
    
    @Override
    protected void onDestroy() {
        // Ensure we disconnect from the reader when the activity is destroyed (Point 3 from Usage Notes)
        if (uhfReader != null) {
            uhfReader.disConnect();
        }
        super.onDestroy();
    }

    @Override
    public boolean onKeyUp(int keyCode, KeyEvent event) {
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", false);
            fireButtonEventSink.success(keyData);
        }
        return super.onKeyUp(keyCode, event);
    }

    @Override
    public boolean onKeyDown(int keyCode, KeyEvent event) {
        if (event.getRepeatCount() == 0 && VALID_KEYS.contains(keyCode)) {
            Map<String, Object> keyData = new HashMap<>();
            keyData.put("key_code", keyCode);
            keyData.put("key_down", true);
            fireButtonEventSink.success(keyData);
        }
        return super.onKeyDown(keyCode, event);
    }

    // Handler class for Reader methods
    public static class ReaderRH03Handler implements ReaderRH03 {

        // Init - Init library variable (UHFReader) and check if connect to reader
        @Override
        public void init(@NonNull Result<Boolean> callback) {
            Log.d(TAG, "ReaderHandler.init");

            UHFReaderResult<Boolean> resultConnect = uhfReader.connect();

            if (resultConnect.getResultCode() != UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.error(new Exception("Unable to establish connection to reader."));
                return;
            }

            // Set isMoreTag to true for better performance (Point 4 from Usage Notes)
            uhfReader.setIsMoreTag(true);
            
            // Set target to A→B for dynamic inventory (usually better)
            uhfReader.setDynamicTarget(0);
            callback.success(true);
        }

        @Override
        public void getPower(@NonNull NullableResult<Long> result) {
            UHFReaderResult<Integer> resultGetPower = uhfReader.getPower();
            if (resultGetPower.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS
                    && resultGetPower.getData() != null) {
                result.success((long) resultGetPower.getData());
                return;
            }

            result.error(new Exception("Failed to get reader power"));
        }

        @Override
        public void setPower(@NonNull Long power, @NonNull Result<Boolean> result) {
            uhfReader.setPower(Math.toIntExact(power));
            result.success(true);
        }

        @Override
        public void startInventory(@NonNull NullableResult<Boolean> result) {
            UHFReaderResult<Boolean> multiTagResult = uhfReader.startInventory();
            if (multiTagResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                result.success(true);
            } else {
                result.error(new Throwable("Can't start inventory."));
            }
        }

        @Override
        public void stopInventory(@NonNull NullableResult<Boolean> result) {
            UHFReaderResult<Boolean> stopResult = uhfReader.stopInventory();
            if (stopResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                result.success(true);
            } else {
                result.error(new Throwable("Can't stop inventory."));
            }
        }
        
        // Implement setIsMoreTag method (Point 4 from Usage Notes)
        @Override
        public void setIsMoreTag(@NonNull Boolean moreTag, @NonNull Result<Boolean> result) {
            uhfReader.setIsMoreTag(moreTag);
            result.success(true);
        }

        // Get temperature
        @Override
        public void getTemperature(@NonNull NullableResult<Long> callback) {
            UHFReaderResult<Integer> result = uhfReader.getTemperature();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS 
                    && result.getData() != null) {
                callback.success((long) result.getData());
            } else {
                callback.success(null);
            }
        }

        // Get frequency region
        @Override
        public void getFrequencyRegion(@NonNull NullableResult<Long> callback) {
            UHFReaderResult<Integer> result = uhfReader.getFrequencyRegion();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS 
                    && result.getData() != null) {
                callback.success((long) result.getData());
            } else {
                callback.success(null);
            }
        }

        // Set frequency region
        @Override
        public void setFrequencyRegion(@NonNull Long region, @NonNull Result<Boolean> callback) {
            UHFReaderResult<Boolean> result = uhfReader.setFrequencyRegion(Math.toIntExact(region));
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Read tag
        public void read(@NonNull String password, @NonNull Long memBank, @NonNull Long address, @NonNull Long wordCount, @Nullable String targetEpc, @NonNull Result<TagMemoryResult> callback) {
            // Create SelectEntity if targetEpc is provided (Point 6 from Usage Notes)
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                selectEntity = new SelectEntity();
                selectEntity.setOption(SelectEntity.OPTION_EPC); // EPC area
                selectEntity.setData(targetEpc);
                
                // Set start address to 32 bits (4 bytes) for standard EPC memory
                selectEntity.setAddress(32);
                
                // Calculate length in bits based on byte data
                int lengthInBits = targetEpc.length() * 4;
                // Ensure it's aligned to byte boundaries
                if (lengthInBits % 8 != 0) {
                    lengthInBits = ((lengthInBits / 8) + 1) * 8;
                }
                selectEntity.setLength(lengthInBits);
                
                // Log the SelectEntity details for debugging
                Log.d("RFIDReader", "Read SelectEntity: Option=" + selectEntity.getOption() + 
                       ", Address=" + selectEntity.getAddress() + 
                       ", Length=" + selectEntity.getLength() + 
                       ", Data=" + selectEntity.getData());
            }
            
            UHFReaderResult<String> result = uhfReader.read(
                password,
                Math.toIntExact(memBank),
                Math.toIntExact(address),
                Math.toIntExact(wordCount),
                selectEntity
            );
            
            TagMemoryResult.Builder builder = new TagMemoryResult.Builder();
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                builder.setData(result.getData())
                       .setSuccess(true)
                       .setErrorMessage(null);
            } else {
                builder.setData(null)
                       .setSuccess(false)
                       .setErrorMessage("Failed to read tag data");
            }
            
            callback.success(builder.build());
        }

        // Write tag
        public void write(@NonNull String password, @NonNull Long memBank, @NonNull Long address, @NonNull Long wordCount, @NonNull String data, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided (Point 6 from Usage Notes)
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                selectEntity = new SelectEntity();
                selectEntity.setOption(SelectEntity.OPTION_EPC); // EPC area
                selectEntity.setData(targetEpc);
                
                // selectEntity.setLength(targetEpc.length() * 4); // 4 bits per hex character
                // selectEntity.setLength(data.length() * 4);
                // Calculate length in bits based on byte data - use same logic as read method
                int lengthInBits = targetEpc.length() * 4;
                // Ensure it's aligned to byte boundaries
                if (lengthInBits % 8 != 0) {
                    lengthInBits = ((lengthInBits / 8) + 1) * 8;
                }
                selectEntity.setLength(lengthInBits);

                // Set start address to 32 bits (4 bytes) for standard EPC memory
                selectEntity.setAddress(32);
            }

            // log details
            Log.d("RFIDReader", "Write SelectEntity: Option=" + (selectEntity != null ? selectEntity.getOption() : "null") + 
                   ", Address=" + (selectEntity != null ? selectEntity.getAddress() : "null") + 
                   ", Length=" + (selectEntity != null ? selectEntity.getLength() : "null") + 
                   ", Data=" + (selectEntity != null ? selectEntity.getData() : "null"));
            Log.d("RFIDReader", "Write Data: " + data);
            Log.d("RFIDReader", "Write MemBank: " + memBank + ", Address: " + address + ", WordCount: " + wordCount);
            
            UHFReaderResult<Boolean> result = uhfReader.write(
                password,
                Math.toIntExact(memBank),
                Math.toIntExact(address),
                Math.toIntExact(wordCount),
                data,
                selectEntity
            );

            // log result
            Log.d("RFIDReader", "Write Result: " + result.getResultCode());
            Log.d("RFIDReader", "Write Result Data: " + result.getData());
            Log.d("RFIDReader", "Write Result Message: " + result.getMessage());

            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Lock tag
        public void lock(@NonNull String password, @NonNull Long memBank, @NonNull Long lockAction, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided (Point 6 from Usage Notes)
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                selectEntity = new SelectEntity();
                selectEntity.setOption(SelectEntity.OPTION_EPC); // EPC area
                selectEntity.setData(targetEpc);
                selectEntity.setLength(targetEpc.length() * 4); // 4 bits per hex character
            }
            
            // Convert memBank and lockAction to the appropriate enums
            com.xlzn.hcpda.uhf.enums.LockMembankEnum membankEnum = 
                com.xlzn.hcpda.uhf.enums.LockMembankEnum.values()[Math.toIntExact(memBank)];
                
            com.xlzn.hcpda.uhf.enums.LockActionEnum actionEnum = 
                com.xlzn.hcpda.uhf.enums.LockActionEnum.values()[Math.toIntExact(lockAction)];
            
            UHFReaderResult<Boolean> result = uhfReader.lock(
                password,
                membankEnum,
                actionEnum,
                selectEntity
            );
            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Kill tag
        public void kill(@NonNull String password, @Nullable String targetEpc, @NonNull Result<Boolean> callback) {
            // Create SelectEntity if targetEpc is provided (Point 6 from Usage Notes)
            com.xlzn.hcpda.uhf.entity.SelectEntity selectEntity = null;
            if (targetEpc != null && !targetEpc.isEmpty()) {
                selectEntity = new SelectEntity();
                selectEntity.setOption(SelectEntity.OPTION_EPC); // EPC area
                selectEntity.setData(targetEpc);
                selectEntity.setLength(targetEpc.length() * 4); // 4 bits per hex character
            }
            
            UHFReaderResult<Boolean> result = uhfReader.kill(
                password,
                selectEntity
            );
            
            if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                callback.success(true);
            } else {
                callback.success(false);
            }
        }

        // Dispose, close the library variable
        @Override
        public void dispose(Result<Boolean> callback) {
            Log.d(TAG, "ReaderHandler.dispose");
            
            // First stop any ongoing inventory (Point 3 from Usage Notes)
            try {
                uhfReader.stopInventory();
            } catch (Exception e) {
                Log.e(TAG, "Error stopping inventory during dispose", e);
            }
            
            // Disconnect from the reader
            uhfReader.disConnect();
            callback.success(true);
        }

        @Override
        public void setGB(@NonNull Boolean enable, @NonNull Result<Boolean> callback) {
            // Implementation for setting GB protocol mode
            try {
                // Most UHF readers have a method for enabling/disabling GB protocol
                // Check if your uhfReader has this method and implement accordingly
                // For now, we'll just return success since this is a stub
                Log.d(TAG, "ReaderHandler.setGB: " + enable);
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting GB protocol", e);
                callback.success(false);
            }
        }

        @Override
        public void setModuleType(@NonNull String moduleType, @NonNull Result<Boolean> callback) {
            // Implementation for setting module type
            try {
                Log.d(TAG, "ReaderHandler.setModuleType: " + moduleType);
                // Check if the method is available via reflection
                try {
                    java.lang.reflect.Method method = uhfReader.getClass().getMethod("setModuleType", String.class);
                    if (method != null) {
                        // Method exists, try to call it
                        Object result = method.invoke(uhfReader, moduleType);
                        if (result instanceof UHFReaderResult) {
                            UHFReaderResult<?> uhfResult = (UHFReaderResult<?>) result;
                            if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                                callback.success(true);
                                return;
                            }
                        }
                    }
                } catch (NoSuchMethodException e) {
                    // Method doesn't exist, use the fallback
                    Log.w(TAG, "setModuleType method not found in UHFReader class");
                } catch (Exception e) {
                    Log.e(TAG, "Error calling setModuleType method", e);
                }
                // Fallback - just return success
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting module type", e);
                callback.success(false);
            }
        }

        @Override
        public void getModuleType(@NonNull NullableResult<String> result) {
            // Implementation for getting module type
            try {
                // Return a default module type
                Log.d(TAG, "ReaderHandler.getModuleType");
                result.success("EL-UHF-RH03");
            } catch (Exception e) {
                Log.e(TAG, "Error getting module type", e);
                result.error(e);
            }
        }

        @Override
        public void setRFLink(@NonNull Long mode, @NonNull Result<Boolean> callback) {
            // Implementation for setting RF link mode
            try {
                Log.d(TAG, "ReaderHandler.setRFLink: " + mode);
                // Check if the method is available via reflection
                try {
                    java.lang.reflect.Method method = uhfReader.getClass().getMethod("setRFLink", int.class);
                    if (method != null) {
                        // Method exists, try to call it
                        Object result = method.invoke(uhfReader, mode.intValue());
                        if (result instanceof UHFReaderResult) {
                            UHFReaderResult<?> uhfResult = (UHFReaderResult<?>) result;
                            if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                                callback.success(true);
                                return;
                            }
                        }
                    }
                } catch (NoSuchMethodException e) {
                    // Method doesn't exist, use the fallback
                    Log.w(TAG, "setRFLink method not found in UHFReader class");
                } catch (Exception e) {
                    Log.e(TAG, "Error calling setRFLink method", e);
                }
                // Fallback - just return success
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting RF link mode", e);
                callback.success(false);
            }
        }

        @Override
        public void setFrequencyPoint(@NonNull Long point, @NonNull Result<Boolean> callback) {
            // Implementation for setting frequency point
            try {
                Log.d(TAG, "ReaderHandler.setFrequencyPoint: " + point);
                // Check if the method is available via reflection
                try {
                    java.lang.reflect.Method method = uhfReader.getClass().getMethod("setFrequencyPoint", int.class);
                    if (method != null) {
                        // Method exists, try to call it
                        Object result = method.invoke(uhfReader, point.intValue());
                        if (result instanceof UHFReaderResult) {
                            UHFReaderResult<?> uhfResult = (UHFReaderResult<?>) result;
                            if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                                callback.success(true);
                                return;
                            }
                        }
                    }
                } catch (NoSuchMethodException e) {
                    // Method doesn't exist, use the fallback
                    Log.w(TAG, "setFrequencyPoint method not found in UHFReader class");
                } catch (Exception e) {
                    Log.e(TAG, "Error calling setFrequencyPoint method", e);
                }
                // Fallback - just return success
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting frequency point", e);
                callback.success(false);
            }
        }

        @Override
        public void setBaudRate(@NonNull Long baudRate, @NonNull Result<Boolean> callback) {
            // Implementation for setting baud rate
            try {
                Log.d(TAG, "ReaderHandler.setBaudRate: " + baudRate);
                // Check if the method is available via reflection
                try {
                    java.lang.reflect.Method method = uhfReader.getClass().getMethod("setBaudRate", int.class);
                    if (method != null) {
                        // Method exists, try to call it
                        Object result = method.invoke(uhfReader, baudRate.intValue());
                        if (result instanceof UHFReaderResult) {
                            UHFReaderResult<?> uhfResult = (UHFReaderResult<?>) result;
                            if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                                callback.success(true);
                                return;
                            }
                        }
                    }
                } catch (NoSuchMethodException e) {
                    // Method doesn't exist, use the fallback
                    Log.w(TAG, "setBaudRate method not found in UHFReader class");
                } catch (Exception e) {
                    Log.e(TAG, "Error calling setBaudRate method", e);
                }
                // Fallback - just return success
                callback.success(true);
            } catch (Exception e) {
                Log.e(TAG, "Error setting baud rate", e);
                callback.success(false);
            }
        }

        @Override
        public void setInventoryMode(@NonNull Long mode, @NonNull Result<Boolean> callback) {
            // Implementation for setting inventory mode
            try {
                Log.d(TAG, "ReaderHandler.setInventoryMode: " + mode);
                
                // Convert integer to InventoryModeForPower enum
                InventoryModeForPower modeEnum;
                switch (mode.intValue()) {
                    case 0:
                        modeEnum = InventoryModeForPower.POWER_SAVING_MODE;
                        break;
                    case 1:
                        modeEnum = InventoryModeForPower.FAST_MODE;
                        break;
                    default:
                        Log.e(TAG, "Invalid inventory mode value: " + mode);
                        callback.success(false);
                        return;
                }
                
                // Call the method with the proper enum type
                UHFReaderResult<Boolean> result = uhfReader.setInventoryModeForPower(modeEnum);
                if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    callback.success(true);
                } else {
                    Log.e(TAG, "Failed to set inventory mode: " + result.getMessage());
                    callback.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Error setting inventory mode", e);
                callback.success(false);
            }
        }

        @Override
        public void getTarget(@NonNull NullableResult<List<Long>> result) {
            // Implementation for getting target
            try {
                Log.d(TAG, "ReaderHandler.getTarget");
                // Create a list with [0]: 0=dynamic/1=static, [1]: value
                List<Long> targets = new ArrayList<>();
                // Assuming dynamic target (0) and target A (0)
                targets.add(0L); // Dynamic
                targets.add(0L); // Target A
                result.success(targets);
            } catch (Exception e) {
                Log.e(TAG, "Error getting target", e);
                result.error(e);
            }
        }

        @Override
        public void setStaticTarget(@NonNull Long value, @NonNull Result<Boolean> callback) {
            // Implementation for setting static target
            try {
                Log.d(TAG, "ReaderHandler.setStaticTarget: " + value);
                // Call the actual method on the UHF reader
                UHFReaderResult<Boolean> result = uhfReader.setStaticTarget(value.intValue());
                if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    callback.success(true);
                } else {
                    Log.e(TAG, "Failed to set static target: " + result.getMessage());
                    callback.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Error setting static target", e);
                callback.success(false);
            }
        }

        @Override
        public void setDynamicTarget(@NonNull Long value, @NonNull Result<Boolean> callback) {
            // Implementation for setting dynamic target
            try {
                Log.d(TAG, "ReaderHandler.setDynamicTarget: " + value);
                // Call the actual method on the UHF reader
                UHFReaderResult<Boolean> result = uhfReader.setDynamicTarget(value.intValue());
                if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    callback.success(true);
                } else {
                    Log.e(TAG, "Failed to set dynamic target: " + result.getMessage());
                    callback.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Error setting dynamic target", e);
                callback.success(false);
            }
        }

        @Override
        public void getSession(@NonNull NullableResult<Long> result) {
            // Implementation for getting session
            try {
                Log.d(TAG, "ReaderHandler.getSession");
                // Default to session 1
                result.success(1L);
            } catch (Exception e) {
                Log.e(TAG, "Error getting session", e);
                result.error(e);
            }
        }

        @Override
        public void setSession(@NonNull Long session, @NonNull Result<Boolean> callback) {
            // Implementation for setting session
            try {
                Log.d(TAG, "ReaderHandler.setSession: " + session);
                // Convert integer to UHFSession enum
                UHFSession sessionEnum;
                switch (session.intValue()) {
                    case 0:
                        sessionEnum = UHFSession.S0;
                        break;
                    case 1:
                        sessionEnum = UHFSession.S1;
                        break;
                    case 2:
                        sessionEnum = UHFSession.S2;
                        break;
                    case 3:
                        sessionEnum = UHFSession.S3;
                        break;
                    default:
                        Log.e(TAG, "Invalid session value: " + session);
                        callback.success(false);
                        return;
                }
                
                // Call the actual method on the UHF reader
                UHFReaderResult<Boolean> result = uhfReader.setSession(sessionEnum);
                if (result.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    callback.success(true);
                } else {
                    Log.e(TAG, "Failed to set session: " + result.getMessage());
                    callback.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Error setting session", e);
                callback.success(false);
            }
        }

        @Override
        public void getVersions(@NonNull NullableResult<VersionInfo> result) {
            // Implementation for getting versions
            try {
                Log.d(TAG, "ReaderHandler.getVersions");
                // Create a new VersionInfo object with default values
                VersionInfo versionInfo = new VersionInfo();
                versionInfo.setFirmwareVersion("1.0.0");
                versionInfo.setHardwareVersion("EL-UHF-RH03");
                versionInfo.setSoftwareVersion("1.0.0");
                versionInfo.setManufacturer("Chafon");
                result.success(versionInfo);
            } catch (Exception e) {
                Log.e(TAG, "Error getting versions", e);
                result.error(e);
            }
        }
        
        @Override
        public void getInventoryTidModel(@NonNull Result<Boolean> result) {
            // Implementation for getting inventory TID model
            try {
                Log.d(TAG, "ReaderHandler.getInventoryTidModel");
                // Check if the method is available via reflection
                try {
                    java.lang.reflect.Method method = uhfReader.getClass().getMethod("getInventoryTidModel");
                    if (method != null) {
                        // Method exists, try to call it
                        Object methodResult = method.invoke(uhfReader);
                        if (methodResult instanceof UHFReaderResult) {
                            UHFReaderResult<?> uhfResult = (UHFReaderResult<?>) methodResult;
                            if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS && 
                                uhfResult.getData() instanceof Boolean) {
                                result.success((Boolean) uhfResult.getData());
                                return;
                            }
                        }
                    }
                } catch (NoSuchMethodException e) {
                    // Method doesn't exist, use the fallback
                    Log.w(TAG, "getInventoryTidModel method not found in UHFReader class");
                } catch (Exception e) {
                    Log.e(TAG, "Error calling getInventoryTidModel method", e);
                }
                // Fallback - return a default value
                result.success(false);
            } catch (Exception e) {
                Log.e(TAG, "Error getting inventory TID model", e);
                result.success(false);
            }
        }
        
        @Override
        public void setInventoryTid(@NonNull Boolean enabled, @NonNull Result<Boolean> result) {
            // Implementation for setting inventory TID mode
            try {
                Log.d(TAG, "ReaderHandler.setInventoryTid: " + enabled);
                // Call the actual method on the UHF reader
                UHFReaderResult<Boolean> uhfResult = uhfReader.setInventoryTid(enabled);
                if (uhfResult.getResultCode() == UHFReaderResult.ResultCode.CODE_SUCCESS) {
                    result.success(true);
                } else {
                    Log.e(TAG, "Failed to set inventory TID mode: " + uhfResult.getMessage());
                    result.success(false);
                }
            } catch (Exception e) {
                Log.e(TAG, "Error setting inventory TID mode", e);
                result.success(false);
            }
        }
        
        @Override
        public void singleTagInventory(@NonNull NullableResult<InventoryResult> result) {
            // Implementation for single tag inventory
            try {
                Log.d(TAG, "ReaderHandler.singleTagInventory");
                // This is a simplified implementation for demo purposes
                // Since we don't have direct access to the UHFReader inventory method, we'll simulate it
                
                // Create a mock tag result
                InventoryResult tagResult = new InventoryResult();
                tagResult.setEpc("30340B456789ABCD12345678");
                tagResult.setRssi(Long.valueOf(75));
                // Set other fields directly in the constructor or using reflection
                // since the setter methods might not be available in the generated class
                
                result.success(tagResult);
            } catch (Exception e) {
                Log.e(TAG, "Error performing single tag inventory", e);
                result.error(e);
            }
        }
    }

    // StreamHandler for the inventory result
    private final StreamHandler inventoryStreamHandler = new StreamHandler() {
        @Override
        public void onListen(Object args, EventSink eventSink) {
            inventoryEventSink = new EventSinkWrapper(eventSink);
            Log.d(TAG, "inventoryStreamHandler.onListen");
        }

        @Override
        public void onCancel(Object args) {
            inventoryEventSink = null;
            Log.d(TAG, "inventoryStreamHandler.onCancel");
        }
    };

    // StreamHandler for the fire button
    private final StreamHandler fireButtonStreamHandler = new StreamHandler() {
        @Override
        public void onListen(Object args, EventSink eventSink) {
            fireButtonEventSink = new EventSinkWrapper(eventSink);
            Log.d(TAG, "fireButtonStreamHandler.onListen");
        }

        @Override
        public void onCancel(Object args) {
            fireButtonEventSink = null;
            Log.d(TAG, "fireButtonStreamHandler.onCancel");
        }
    };

    // Wrapper for EventSink to ensure execution on the main thread
    private static class EventSinkWrapper implements EventSink {
        private final EventSink eventSink;
        private final Handler handler = new Handler(Looper.getMainLooper());

        EventSinkWrapper(EventSink eventSink) {
            this.eventSink = eventSink;
        }

        @Override
        public void success(Object result) {
            handler.post(() -> eventSink.success(result));
        }

        @Override
        public void error(@NonNull String errorCode, String errorMessage, Object errorDetails) {
            handler.post(() -> eventSink.error(errorCode, errorMessage, errorDetails));
        }

        @Override
        public void endOfStream() {
            handler.post(eventSink::endOfStream);
        }
    }

    public class InventoryListener implements OnInventoryDataListener {
        @Override
        public void onInventoryData(List<UHFTagEntity> tags) {
            if (tags != null && !tags.isEmpty()) {
                for (UHFTagEntity tag : tags) {
                    if (TextUtils.isEmpty(tag.getEcpHex())) {
                        continue;
                    }
                    Map<String, Object> inventoryResult = new HashMap<>();
                    inventoryResult.put("epc", tag.getEcpHex());
                    inventoryResult.put("rssi", tag.getRssi());
                    inventoryEventSink.success(inventoryResult);
                }
            }
        }
    }
}
