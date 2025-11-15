import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

// Hàm main, điểm khởi đầu của ứng dụng.
void main() {
  // Bắt đầu chạy ứng dụng với widget gốc là MyApp.
  runApp(const MyApp());
}

// Widget gốc của ứng dụng, không có trạng thái (stateless).
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp là widget chứa các cấu hình chung cho ứng dụng Material Design.
    return MaterialApp(
      title: 'Permission Checker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Đặt PermissionScreen làm màn hình chính.
      home: const PermissionScreen(),
    );
  }
}

// Widget chính của ứng dụng, là một StatefulWidget vì trạng thái của các quyền có thể thay đổi.
class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

// Lớp State chứa toàn bộ logic và trạng thái của PermissionScreen.
class _PermissionScreenState extends State<PermissionScreen> {
  // Các biến để lưu trữ trạng thái hiện tại của từng quyền.
  // Mặc định là 'denied' (bị từ chối).
  PermissionStatus _gpsStatus = PermissionStatus.denied;
  PermissionStatus _cameraStatus = PermissionStatus.denied;
  PermissionStatus _manageStorageStatus = PermissionStatus.denied;

  // Phương thức này được gọi một lần duy nhất khi widget được chèn vào cây widget.
  @override
  void initState() {
    super.initState();
    // Kiểm tra trạng thái của các quyền ngay khi màn hình được tải.
    _checkPermissions();
  }

  // Hàm bất đồng bộ để kiểm tra trạng thái hiện tại của tất cả các quyền.
  Future<void> _checkPermissions() async {
    final gps = await Permission.location.status;
    final camera = await Permission.camera.status;
    final storage = await Permission.manageExternalStorage.status;
    
    // Gọi setState để báo cho Flutter biết rằng trạng thái đã thay đổi và cần vẽ lại giao diện.
    setState(() {
      _gpsStatus = gps;
      _cameraStatus = camera;
      _manageStorageStatus = storage;
    });
  }

  // Yêu cầu quyền truy cập GPS khi người dùng nhấn nút.
  Future<void> _requestGps() async {
    // Luôn kiểm tra trạng thái trước khi yêu cầu.
    var status = await Permission.location.status;
    // Nếu đã bị từ chối vĩnh viễn, hướng dẫn người dùng đến cài đặt.
    if (status.isPermanentlyDenied) {
      _showSettingsDialog();
      return;
    }
     // Nếu chưa được cấp, thì mới yêu cầu quyền.
    if (!status.isGranted) {
      status = await Permission.location.request();
    }
    // Cập nhật lại giao diện với trạng thái cuối cùng.
    setState(() {
      _gpsStatus = status;
    });
  }

  // Yêu cầu quyền truy cập Camera.
  Future<void> _requestCamera() async {
    var status = await Permission.camera.status;
    if (status.isPermanentlyDenied) {
      _showSettingsDialog();
      return;
    }
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    setState(() {
      _cameraStatus = status;
    });
  }

  // *** THAY ĐỔI: Cập nhật logic để yêu cầu quyền MANAGE_EXTERNAL_STORAGE ***
  Future<void> _requestStorage() async {
    // Đây là quyền đặc biệt, nó sẽ mở màn hình cài đặt của hệ thống.
    var status = await Permission.manageExternalStorage.request();
    
    setState(() {
      _manageStorageStatus = status;
    });
  }

  // Hiển thị một hộp thoại (AlertDialog) để hướng dẫn người dùng đến màn hình cài đặt của ứng dụng.
  Future<void> _showSettingsDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Quyền bị từ chối'),
          content: const Text('Bạn đã từ chối vĩnh viễn quyền này. Vui lòng vào cài đặt để bật lại.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Hủy'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Cài đặt'),
              onPressed: () {
                // Mở màn hình cài đặt hệ thống cho ứng dụng này.
                openAppSettings();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // Phương thức build chịu trách nhiệm xây dựng giao diện người dùng (UI).
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Permission Checker'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Các nút để người dùng nhấn và yêu cầu quyền.
              ElevatedButton(
                onPressed: _requestGps,
                child: const Text('Hỏi quyền GPS'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _requestCamera,
                child: const Text('Hỏi quyền Camera'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _requestStorage,
                child: const Text('Hỏi quyền Bộ nhớ'),
              ),
              const SizedBox(height: 30),
              // Hiển thị trạng thái của từng quyền.
              _buildPermissionStatus('GPS', _gpsStatus),
              _buildPermissionStatus('Camera', _cameraStatus),
              // *** THAY ĐỔI: Hiển thị trạng thái của quyền quản lý bộ nhớ ***
              _buildPermissionStatus('Bộ nhớ', _manageStorageStatus),
            ],
          ),
        ),
      ),
    );
  }

  // Widget trợ giúp để hiển thị tên và trạng thái của một quyền.
  Widget _buildPermissionStatus(String name, PermissionStatus status) {
    // RichText cho phép định dạng các phần văn bản khác nhau (màu sắc, kiểu chữ) trong cùng một widget.
    return RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.copyWith(fontSize: 14.0),
        children: <TextSpan>[
          // Tên quyền được in đậm.
          TextSpan(text: '$name: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          // Trạng thái được tô màu dựa trên giá trị của nó.
          // `status.toString()` chuyển enum thành chuỗi, ví dụ: "PermissionStatus.granted".
          TextSpan(text: status.toString(), style: TextStyle(color: _getStatusColor(status))),
        ],
      ),
    );
  }

  // Phương thức trợ giúp trả về màu sắc tương ứng với mỗi trạng thái quyền.
  Color _getStatusColor(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.denied:
        return Colors.red; // Màu đỏ nếu bị từ chối
      case PermissionStatus.granted:
        return Colors.green; // Màu xanh nếu được cấp
      case PermissionStatus.permanentlyDenied:
        return Colors.orange; // Màu cam nếu bị từ chối vĩnh viễn
      default:
        return Colors.black; // Màu đen cho các trường hợp khác
    }
  }
}
