package com.example.flutter_uhf_rh03;

import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.EventChannel;
import io.flutter.plugin.common.BinaryMessenger;
import android.util.Log;

import com.xlzn.hcpda.uhf.UHFReader;
import com.xlzn.hcpda.uhf.entity.UHFReaderResult;

/** ReaderRH03Plugin */
public class ReaderRH03Plugin implements FlutterPlugin {
  private static final String TAG = "ReaderRH03Plugin";
  private static UHFReader uhfReader = new UHFReader();
  
  private MethodChannel methodChannel;
  private EventChannel inventoryEventChannel;
  private EventChannel fireButtonEventChannel;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    setupChannels(binding.getBinaryMessenger(), binding.getApplicationContext().getPackageName());
  }

  // Method for manual registration from MainActivity
  public void onAttachedToEngine(BinaryMessenger messenger, String packageName) {
    setupChannels(messenger, packageName);
  }

  private void setupChannels(BinaryMessenger messenger, String packageName) {
    // Method channel for direct communication
    methodChannel = new MethodChannel(messenger, "rh03_reader_direct");
    methodChannel.setMethodCallHandler(
        (call, result) -> {
            Log.d(TAG, "Method call: " + call.method);
            try {
                switch (call.method) {
                    case "connect":
                        boolean connectResult = uhfReader.connect().getData() != null;
                        Log.d(TAG, "Connect result: " + connectResult);
                        result.success(connectResult);
                        break;
                    case "disconnect":
                        uhfReader.disConnect();
                        result.success(true);
                        break;
                    case "startInventory":
                        result.success(uhfReader.startInventory().getData() != null);
                        break;
                    case "stopInventory":
                        result.success(uhfReader.stopInventory().getData() != null);
                        break;
                    case "getPower":
                        result.success(uhfReader.getPower().getData());
                        break;
                    case "setPower":
                        Integer power = call.argument("power");
                        if (power != null) {
                            uhfReader.setPower(power);
                            result.success(true);
                        } else {
                            result.error("INVALID_ARGUMENT", "Power value is required", null);
                        }
                        break;
                    case "getTemperature":
                        result.success(uhfReader.getTemperature().getData());
                        break;
                    case "getFrequencyRegion":
                        result.success(uhfReader.getFrequencyRegion().getData());
                        break;
                    case "setFrequencyRegion":
                        Integer region = call.argument("region");
                        if (region != null) {
                            uhfReader.setFrequencyRegion(region);
                            result.success(true);
                        } else {
                            result.error("INVALID_ARGUMENT", "Region value is required", null);
                        }
                        break;
                    case "getEpcTidUserMode":
                        // This would need the actual implementation if available
                        result.success(0);
                        break;
                    case "setEpcTidUserMode":
                        // This would need the actual implementation if available
                        result.success(true);
                        break;
                    case "getBaudRate":
                        // This would need the actual implementation if available
                        result.success(115200);
                        break;
                    case "setBaudRate":
                        // This would need the actual implementation if available
                        result.success(true);
                        break;
                    case "setIsMoreTag":
                        // This would need the actual implementation if available
                        result.success(true);
                        break;
                    default:
                        result.notImplemented();
                }
            } catch (Exception e) {
                Log.e(TAG, "Error in method call: " + call.method, e);
                result.error("READER_ERROR", e.getMessage(), null);
            }
        }
    );
    
    // Set up event channels
    inventoryEventChannel = new EventChannel(messenger, packageName + "/inventory_result");
    fireButtonEventChannel = new EventChannel(messenger, packageName + "/fire_button");
    
    // We'll set the stream handlers in the MainActivity
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    methodChannel.setMethodCallHandler(null);
    inventoryEventChannel.setStreamHandler(null);
    fireButtonEventChannel.setStreamHandler(null);
    methodChannel = null;
    inventoryEventChannel = null;
    fireButtonEventChannel = null;
  }
}
