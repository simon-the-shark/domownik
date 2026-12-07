import "package:serverpod/serverpod.dart";
import "package:serverpod_cloud_storage/serverpod_cloud_storage.dart";
import "package:serverpod_cloud_storage_s3/serverpod_cloud_storage_s3.dart";
import "package:serverpod_cloud_storage_s3_compat/serverpod_cloud_storage_s3_compat.dart";

/// The storage id attachments are kept in.
const attachmentStorageId = "private";

/// Registers the cloud storages.
///
/// `s3Endpoint` (Garage and any other S3-compatible store) plus a bucket, region and keys sends private
/// files there. The same keys without an endpoint use AWS. With nothing set, files stay in the database.
Future<void> addAttachmentStorage(Serverpod pod) async {
  pod.loadCustomPasswords([
    (envName: "SERVERPOD_S3_ENDPOINT", alias: "s3Endpoint"),
    (envName: "SERVERPOD_S3_BUCKET", alias: "s3Bucket"),
    (envName: "SERVERPOD_S3_REGION", alias: "s3Region"),
    (envName: "SERVERPOD_AWS_ACCESS_KEY_ID", alias: "AWSAccessKeyId"),
    (envName: "SERVERPOD_AWS_SECRET_KEY", alias: "AWSSecretKey"),
  ]);
  final endpoint = pod.getPassword("s3Endpoint");
  final bucket = pod.getPassword("s3Bucket");
  final region = pod.getPassword("s3Region");
  final accessKey = pod.getPassword("AWSAccessKeyId");
  final secretKey = pod.getPassword("AWSSecretKey");
  final configured = bucket != null && region != null && accessKey != null && secretKey != null;
  if (configured && endpoint != null) {
    pod.addCloudStorage(
      S3CompatCloudStorage(
        storageId: attachmentStorageId,
        accessKey: accessKey,
        secretKey: secretKey,
        bucket: bucket,
        region: region,
        public: false,
        endpoints: CustomEndpointConfig(baseUri: Uri.parse(endpoint), serviceName: "Garage"),
        uploadStrategy: PresignedPutUploadStrategy(),
      ),
    );
  } else if (configured) {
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
