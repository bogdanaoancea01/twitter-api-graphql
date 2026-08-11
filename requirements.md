# Project

### Create Comment Mutation

- The API will receive a tweet's `uuid` and a text message.
- Scans the comment's content for URLs, same as tweets do.
- Extracts Open Graph Metadata from those URLs and saves it against the comment for later
  querying.
- Commenting against a `tweetUuid` that doesn't exist returns a GraphQL error, not a comment with
  a `null` field.

```graphql
type CommentCreateInput {
    tweetUuid: ID!
    content: String!
}

mutation($input: CommentCreateInput!) {
    commentCreate(input: $input) {
        comment {
            uuid
        }
    }
}
```

Example variables:
```json
{
  "input": {
    "tweetUuid": "1231-1231-1231-1231",
    "content": "This is exactly the ladder I needed: https://ogp.me/"
  }
}
```

Returns:

```json
{
  "comment": {
    "uuid": "9911-9911-9911-9911"
  }
}
```

### List Tweets Query

Update the existing `tweets` query so each tweet also exposes its comments, resources and all.

```graphql
type Comment {
    uuid: ID!
    content: String!
    resources: [ResourceDescription]!
}

type Tweet {
    uuid: ID!
    content: String!
    resources: [ResourceDescription]!
    comments: [Comment]!
}

query {
    tweets {
        uuid
        content
        resources {
            title
            description
            url
            image {
                url
            }
        }
        comments {
            uuid
            content
            resources {
                title
                description
                url
                image {
                    url
                }
            }
        }
    }
}
```

Example Return:

```json
{
  "tweets": [
    {
      "uuid": "1231-1231-1231-1231",
      "content": "Best thing I found in a while: https://ogp.me/",
      "resources": [
        {
          "title": "Open Graph protocol",
          "description": "The Open Graph protocol enables any web page to become a rich object in a social graph.",
          "url": "https://ogp.me/",
          "image": {
            "url": "https://ogp.me/logo.png"
          }
        }
      ],
      "comments": [
        {
          "uuid": "9911-9911-9911-9911",
          "content": "This is exactly the ladder I needed: https://ogp.me/",
          "resources": [
            {
              "title": "Open Graph protocol",
              "description": "The Open Graph protocol enables any web page to become a rich object in a social graph.",
              "url": "https://ogp.me/",
              "image": {
                "url": "https://ogp.me/logo.png"
              }
            }
          ]
        }
      ]
    }
  ]
}
```