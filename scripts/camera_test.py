import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
import cv2
import message_filters
import numpy as np

class StereoViewer(Node):
    def __init__(self):
        super().__init__('stereo_viewer')
        self.bridge = CvBridge()

        # 1. Subscribe to both RGB and Depth topics
        self.sub_left_rgb = message_filters.Subscriber(self, Image, '/left_rgb')
        self.sub_right_rgb = message_filters.Subscriber(self, Image, '/right_rgb')
        # UPDATE THESE to match your exact depth topic names
        self.sub_left_depth = message_filters.Subscriber(self, Image, '/left_depth') 
        self.sub_right_depth = message_filters.Subscriber(self, Image, '/right_depth')

        # 2. Synchronize all 4 messages simultaneously
        self.ts = message_filters.ApproximateTimeSynchronizer(
            [self.sub_left_rgb, self.sub_right_rgb, self.sub_left_depth, self.sub_right_depth], 
            queue_size=10, 
            slop=0.1
        )
        self.ts.registerCallback(self.image_callback)

        self.get_logger().info('Stereo Viewer Node started. Waiting for synchronized RGB and Depth images...')

    def image_callback(self, left_rgb_msg, right_rgb_msg, left_depth_msg, right_depth_msg):
        try:
            # 3. Convert RGB to OpenCV format
            cv_left_rgb = self.bridge.imgmsg_to_cv2(left_rgb_msg, desired_encoding='bgr8')
            cv_right_rgb = self.bridge.imgmsg_to_cv2(right_rgb_msg, desired_encoding='bgr8')

            # 4. Convert Depth (32-bit float in meters)
            cv_left_depth_raw = self.bridge.imgmsg_to_cv2(left_depth_msg, desired_encoding='32FC1')
            cv_right_depth_raw = self.bridge.imgmsg_to_cv2(right_depth_msg, desired_encoding='32FC1')

            # 5. Clean up NaNs/Infinities (common in simulated depth skies/voids)
            cv_left_depth_clean = np.nan_to_num(cv_left_depth_raw, nan=0.0, posinf=0.0, neginf=0.0)
            cv_right_depth_clean = np.nan_to_num(cv_right_depth_raw, nan=0.0, posinf=0.0, neginf=0.0)

            # 6. Normalize depth to 8-bit (0-255) for visualization
            cv_left_depth_norm = cv2.normalize(cv_left_depth_clean, None, 0, 255, cv2.NORM_MINMAX, dtype=cv2.CV_8U)
            cv_right_depth_norm = cv2.normalize(cv_right_depth_clean, None, 0, 255, cv2.NORM_MINMAX, dtype=cv2.CV_8U)

            # 7. Apply a ColorMap (JET) to make depth differences highly visible
            cv_left_depth_color = cv2.applyColorMap(cv_left_depth_norm, cv2.COLORMAP_JET)
            cv_right_depth_color = cv2.applyColorMap(cv_right_depth_norm, cv2.COLORMAP_JET)

            # 8. Build a 2x2 Grid 
            # Top row: Left RGB | Right RGB
            top_row = cv2.hconcat([cv_left_rgb, cv_right_rgb])
            # Bottom row: Left Depth | Right Depth
            bottom_row = cv2.hconcat([cv_left_depth_color, cv_right_depth_color])
            
            # Combine rows vertically
            grid_image = cv2.vconcat([top_row, bottom_row])

            # 9. Display the grid
            cv2.imshow("Isaac Sim Stereo - Top: RGB | Bottom: Depth", grid_image)
            cv2.waitKey(1)

        except Exception as e:
            self.get_logger().error(f"Failed to process images: {e}")

def main(args=None):
    rclpy.init(args=args)
    node = StereoViewer()
    
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        node.get_logger().info('Shutting down Stereo Viewer...')
    finally:
        node.destroy_node()
        cv2.destroyAllWindows()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
