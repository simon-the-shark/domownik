import "package:serverpod/serverpod.dart";
import "package:serverpod_cloud_storage/serverpod_cloud_storage.dart";
import "package:serverpod_cloud_storage_s3/serverpod_cloud_storage_s3.dart";

/// The storage id attachments are kept in.
const attachmentStorageId = "private";

/// Registers the cloud storages. With an S3 bucket configured (passwords `s3Bucket`, `s3Region`, `AWSAccessKeyId`,
/// `AWSSecretKey`, or the matching `SERVERPOD_*` environment variables) private files go to S3; otherwise to
/// Serverpod Cloud, falling back to the database.
Future<void> addAttachmentStorage(Serverpod pod) async {
  pod.loadCustomPasswords([
    (envName: "SERVERPOD_S3_BUCKET", alias: "s3Bucket"),
    (envName: "SERVERPOD_S3_REGION", alias: "s3Region"),
    (envName: "SERVERPOD_AWS_ACCESS_KEY_ID", alias: "AWSAccessKeyId"),
    (envName: "SERVERPOD_AWS_SECRET_KEY", alias: "AWSSecretKey"),
  ]);
  final bucket = pod.getPassword("s3Bucket");
  final region = pod.getPassword("s3Region");
  final hasKeys = pod.getPassword("AWSAccessKeyId") != null && pod.getPassword("AWSSecretKey") != null;
  if (bucket != null && region != null && hasKeys) {
    pod.addCloudStorage(
      S3CloudStorage(serverpod: pod, storageId: attachmentStorageId, public: false, region: region, bucket: bucket),
    );
  } else {
    pod.addCloudStorage(
      await ServerpodCloudProvider.private(fallback: () => DatabaseCloudStorage(attachmentStorageId)),
    );
  }
  pod.addCloudStorage(await ServerpodCloudProvider.public(fallback: () => DatabaseCloudStorage("public")));
}
