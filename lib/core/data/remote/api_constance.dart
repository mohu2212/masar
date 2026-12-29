/// Paths of the routing server. The base URL ends with a slash, they do not
/// start with one.
abstract final class ApiConstance {
  static String nearest(String coordinate) => 'nearest/v1/driving/$coordinate';

  static String route(String coordinates) => 'route/v1/driving/$coordinates';
}
