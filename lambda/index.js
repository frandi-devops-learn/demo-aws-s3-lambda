const { S3Client, PutObjectCommand } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

const s3Client = new S3Client({ region: process.env.AWS_REGION || 'us-east-1' });
const BUCKET_NAME = process.env.BUCKET_NAME;

exports.handler = async (event) => {
    try {
        let body = event.body;
        if (event.isBase64Encoded) {
            body = Buffer.from(body, 'base64').toString('utf8');
        }
        
        const parsedBody = JSON.parse(body || '{}');
        
        // CORRECTION FALLBACK: This checks for both camelCase and lowercase JSON payloads
        // ensuring compatibility regardless of how your HTML javascript fields are labeled.
        const filename = parsedBody.fileName || parsedBody.filename || 'photo.jpg';
        const contentType = parsedBody.contentType || 'image/jpeg';
        
        const uniqueFilename = `${Date.now()}-${filename}`;
        const fileKey = `uploads/${uniqueFilename}`;
        
        const command = new PutObjectCommand({
            Bucket: BUCKET_NAME,
            Key: fileKey,
            ContentType: contentType,
        });
        
        const signedUrl = await getSignedUrl(s3Client, command, { expiresIn: 300 });
        
        return {
            statusCode: 200,
            headers: {
                'Content-Type': 'application/json',
                // Access-Control headers are omitted here intentionally to avoid 
                // header duplication conflicts with your lambda.tf settings.
            },
            body: JSON.stringify({
                uploadUrl: signedUrl,
                fileKey: fileKey,
                message: 'Use this URL to upload your file directly to S3'
            }),
        };
        
    } catch (error) {
        console.error("Error generating presigned URL:", error);
        return {
            statusCode: 500,
            headers: {
                'Content-Type': 'application/json',
            },
            body: JSON.stringify({ error: error.message }),
        };
    }
};