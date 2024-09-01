package objectstore

import (
	"context"
	"io"
	"path"
	"time"

	"github.com/aws/aws-sdk-go-v2/aws"
	awsConfig "github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/credentials"
	"github.com/aws/aws-sdk-go-v2/feature/s3/manager"
	"github.com/aws/aws-sdk-go-v2/service/s3"
	"github.com/aws/aws-sdk-go-v2/service/s3/types"
	"gitlab.com/gitlab-org/labkit/log"

	"gitlab.com/gitlab-org/gitlab/workhorse/internal/config"
)

// S3Object represents an object stored in Amazon S3.
type S3Object struct {
	credentials config.S3Credentials
	config      config.S3Config
	objectName  string
	uploaded    bool

	*uploader
}

// normalizeKey preserves the behavior of AWS SDK v1 of dropping leading slashes in object names.
// Previously URLs would be cleaned unless DisableRestProtocolURICleaning were set to true;
// this no longer happens in AWS SDK v2.
// In practice, we generally don't create objects with these slashes present, but we saw test
// failures when we mixed the new AWS SDK v2 code with the test set up that used AWS SDK v1.
// See https://docs.aws.amazon.com/sdk-for-go/api/aws/#Config
// and https://github.com/aws/aws-sdk-go/blob/02c1f723b528251a45068001bee8b56d904d7484/private/protocol/rest/build.go#L137-L139
// for more details.
func normalizeKey(key string) string {
	return path.Clean(key)
}

// NewS3Object creates a new S3Object with the provided object name, S3 credentials, and S3 config.
func NewS3Object(objectName string, s3Credentials config.S3Credentials, s3Config config.S3Config) (*S3Object, error) {
	o := &S3Object{
		credentials: s3Credentials,
		config:      s3Config,
		objectName:  objectName,
	}

	o.uploader = newUploader(o)
	return o, nil
}

func setEncryptionOptions(input *s3.PutObjectInput, s3Config config.S3Config) {
	if s3Config.ServerSideEncryption != "" {
		input.ServerSideEncryption = types.ServerSideEncryption(s3Config.ServerSideEncryption)

		if s3Config.ServerSideEncryption == string(types.ServerSideEncryptionAwsKms) && s3Config.SSEKMSKeyID != "" {
			input.SSEKMSKeyId = aws.String(s3Config.SSEKMSKeyID)
		}
	}
}

// Upload uploads the S3 object with the provided context and reader.
func (s *S3Object) Upload(ctx context.Context, r io.Reader) error {
	client, err := setupS3Client(s.credentials, s.config)
	if err != nil {
		log.WithError(err).Error("error setting up S3 client in upload")
		return err
	}

	uploader := manager.NewUploader(client)

	input := &s3.PutObjectInput{
		Bucket: aws.String(s.config.Bucket),
		Key:    aws.String(normalizeKey(s.objectName)),
		Body:   r,
	}

	setEncryptionOptions(input, s.config)

	_, err = uploader.Upload(ctx, input)
	if err != nil {
		log.WithError(err).Error("error uploading S3 session")
		return err
	}

	s.uploaded = true

	return nil
}

// ETag returns the ETag of the S3 object.
func (s *S3Object) ETag() string {
	return ""
}

// Abort aborts the multipart upload by deleting the object.
func (s *S3Object) Abort() {
	s.Delete()
}

// Delete deletes the S3 object if it has been uploaded.
func (s *S3Object) Delete() {
	if !s.uploaded {
		return
	}

	client, err := setupS3Client(s.credentials, s.config)
	if err != nil {
		log.WithError(err).Error("error setting up S3 client in delete")
		return
	}

	input := &s3.DeleteObjectInput{
		Bucket: aws.String(s.config.Bucket),
		Key:    aws.String(normalizeKey(s.objectName)),
	}

	// We can't use the request context because in a successful
	// case, the original request has already completed.
	deleteCtx, cancel := context.WithTimeout(context.Background(), 60*time.Second) // lint:allow context.Background
	defer cancel()

	_, err = client.DeleteObject(deleteCtx, input)
	if err != nil {
		log.WithError(err).Error("error deleting S3 object", err)
	}
}

// setupS3Config sets up the S3 configuration, including credentials and region.
func setupS3Client(s3Creds config.S3Credentials, s3Config config.S3Config) (*s3.Client, error) {
	options := []func(*awsConfig.LoadOptions) error{
		awsConfig.WithRegion(s3Config.Region),
	}

	if s3Creds.AwsAccessKeyID != "" && s3Creds.AwsSecretAccessKey != "" {
		options = append(options,
			awsConfig.WithCredentialsProvider(
				credentials.NewStaticCredentialsProvider(s3Creds.AwsAccessKeyID, s3Creds.AwsSecretAccessKey, "")))
	}

	cfg, err := awsConfig.LoadDefaultConfig(context.TODO(), options...)
	if err != nil {
		return nil, err
	}

	client := s3.NewFromConfig(cfg, func(o *s3.Options) {
		if s3Config.Endpoint != "" {
			o.BaseEndpoint = aws.String(s3Config.Endpoint)
		}
		o.UsePathStyle = s3Config.PathStyle
	})

	return client, nil
}
