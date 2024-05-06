SELECT "namespaces"."id" FROM
     ((
        SELECT
            "namespaces"."id"
        FROM
            "namespaces"
        WHERE
            "namespaces"."type" = 'User'
            AND "namespaces"."owner_id" = 1
            AND "namespaces"."organization_id" = 1)
    UNION (
        SELECT
            "namespaces"."id"
        FROM
            "namespaces"
            INNER JOIN "members" ON "namespaces"."id" = "members"."source_id")) namespaces
    LEFT OUTER JOIN "gitlab_subscriptions" ON "gitlab_subscriptions"."namespace_id" = "namespaces"."id"
WHERE
            "members"."type" = 'GroupMember'
            AND "namespaces"."organization_id" = 1
            AND "members"."source_type" = 'Namespace'
            AND "members"."member_namespace_id" = "namespaces".id
            AND "namespaces"."type" = 'Group'
            AND "members"."user_id" = 1
            AND "members"."requested_at" IS NULL
            AND (access_level >= 10)
            AND "members"."access_level" IN (20, 30, 40, 50)
            AND "namespaces"."parent_id" IS NULL
    AND "gitlab_subscriptions"."hosted_plan_id" IN (
        SELECT
            "plans"."id"
        FROM
            "plans"
        WHERE
            "plans"."name" IN ('bronze', 'silver', 'premium', 'gold', 'ultimate', 'ultimate_trial', 'ultimate_trial_paid_customer', 'premium_trial', 'opensource'))
/*application:console,db_config_name:main,console_hostname:tkgl2.local,console_username:tkuah,line:/ee/app/models/ee/user.rb:409:in `belongs_to_paid_namespace?'*/

