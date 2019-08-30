# AWS Lambda + Gitlab

Gitlab allows users to easily deploy AWS Lambda functions and create rich serverless applications

Gitlab supports deployment of functions to AWS Lambda using a combination of Serverless Framework + gitlab-ci.


## Quickstart - Create a AWS Lambda function + API Gateway

Getting gitlab-ci to work with Serverless Framework is incredibly simple.

In the following example, you will create a basic AWS Lambda Nodejs function. This Lambda function will be linked to a API Gateway endpoint.


## Overview

The example consists of 4 steps

1. Creating a serverless handler function
1. Creating a serverless.yml file
1. Crafting the .gitlab-ci file
1. Setting up your AWS credentials with your Gitlab account
1. Deploying your function

Lets take it step by step.

## 1. Creating a serverless handler function

Your Lambda function will be the primary handler of requests. In this case we will create a very simple Nodejs "Hello" function

```
'use strict';

module.exports.hello = async event => {
  return {
    statusCode: 200,
    body: JSON.stringify(
      {
        message: 'Your function executed successfully!'
      },
      null,
      2
    ),
  };
};


``` 

Place this code in the file `src/handler.js`.
`src` is the standard location for serverless functions, but is customizable should you desire that.

In our case `module.exports.hello` will be utilized later in the `serverless.`

You can learn more about the AWS Lambda Nodejs function handler and all its various options here: [https://docs.aws.amazon.com/lambda/latest/dg/nodejs-prog-model-handler.html]

## 2. Creating a serverless.yml file

In the root of your project, create a `serverless.yml` file that will contain configuration specifics for the Serverless Framework.

Put the following code in the file:

```
service: gitlab-example
provider:
  name: aws
  runtime: nodejs10.x

functions:
  hello:
    handler: src/handler.hello
    events:
      - http: GET hello
```

Our function contains a handler and a event. The handler definition will provision the Lambda function using the source code located `src/handler.hello`. The `events` declaration will create a AWS API Gateway endpoint to receive external requests and hand them over to the lambda function.

You can read more about the available properties and additional configuration possibilities here: https://serverless.com/framework/docs/providers/aws/guide/serverless.yml/

## 3. Crafting the .gitlab-ci file

In a `.gitlab-ci.yml` file, place the following code:

```
image: node:latest

variables:
  AWS_ACCESS_KEY_ID: $AWS_ACCESS_KEY_ID
  AWS_SECRET_ACCESS_KEY: $AWS_SECRET_ACCESS_KEY

stages:
  - build
  - deploy

build:
  stage: build
  script:
    - npm install -g serverless

staging:
  stage: deploy
  before_script:
    - npm config set prefix /usr/local
    - npm install -g serverless
  script:
    - serverless deploy --stage staging --verbose
  only:
    - master
    - tags
  environment: staging

```
This example code does the following:

1. Uses the `node:latest` image for all Gitlab CI builds
1. Assigns 2 environment variables to handle your AWS credentials
1. Defines 2 stages: build and deploy (with "build" not technically being required but is just a best practice)
1. The deploy stage installs the `serverless framework` and deploys the serverless function to your AWS account using the AWS credentials defined above.

## 4. Setting up your AWS credentials with your Gitlab account

In order to interact with your AWS account, the .gitlab-ci.yml requires both $AWS_ACCESS_KEY_ID and $AWS_SECRET_ACCESS_KEY be defined in your Gitlab settings under Settings > CI/CD > Variables. Define

## 4. Deploying your function

Deploying your function is very simple, just `git push` to your Gitlab repository and the Gitlab build pipeline will automatically deploy your function.


## Example code

To see the example code for this quickstart please follow the link below:

- [Nodejs example](https://gitlab.com/gitlab-org/serverless/examples/serverless-framework-js): Deploy a AWS Lambda Javascript function + API Gateway using Serverless Framework and gitlab-ci



