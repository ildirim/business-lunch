import { Flex, Spin } from 'antd';

export function RouteFallback() {
  return (
    <Flex align="center" justify="center" style={{ minHeight: 320 }}>
      <Spin />
    </Flex>
  );
}
