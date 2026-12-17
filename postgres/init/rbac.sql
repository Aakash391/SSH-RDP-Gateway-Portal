BEGIN;

-- Database-side references to existing LDAP groups.

INSERT INTO guacamole_entity (name, type)
VALUES
    ('SSH Users', 'USER_GROUP'),
    ('Desktop Users', 'USER_GROUP')
ON CONFLICT DO NOTHING;

-- Associate entity references with Guacamole's
-- user-group permission model.

INSERT INTO guacamole_user_group (entity_id)
SELECT entity_id
FROM guacamole_entity
WHERE type = 'USER_GROUP'
AND name IN ('SSH Users', 'Desktop Users')
ON CONFLICT DO NOTHING;

-- Grant SSH Users access to SSH connections.

INSERT INTO guacamole_connection_permission (
    entity_id,
    connection_id,
    permission
)
SELECT
    e.entity_id,
    c.connection_id,
    'READ'
FROM guacamole_entity e
CROSS JOIN guacamole_connection c
WHERE e.name = 'SSH Users'
AND e.type = 'USER_GROUP'
AND c.protocol = 'ssh'
AND c.connection_name IN (
    'Linux Server 1',
    'Linux Server 2'
)
ON CONFLICT DO NOTHING;

-- Grant Desktop Users access to the RDP connection.

INSERT INTO guacamole_connection_permission (
    entity_id,
    connection_id,
    permission
)
SELECT
    e.entity_id,
    c.connection_id,
    'READ'
FROM guacamole_entity e
CROSS JOIN guacamole_connection c
WHERE e.name = 'Desktop Users'
AND e.type = 'USER_GROUP'
AND c.protocol = 'rdp'
AND c.connection_name = 'Linux Desktop'
ON CONFLICT DO NOTHING;

COMMIT;