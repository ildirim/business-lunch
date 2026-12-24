import { PictureOutlined } from '@ant-design/icons';
import { Avatar, Image } from 'antd';

export function LogoAvatar({ src, name, size = 40 }: { src?: string | null; name: string; size?: number }) {
  return (
    <Avatar shape="square" size={size} src={src ?? undefined} style={{ background: src ? undefined : '#e6f4ef', color: '#1f6f50', flexShrink: 0 }}>
      {name.slice(0, 1).toUpperCase()}
    </Avatar>
  );
}

export function ImageThumb({ src, size = 64 }: { src?: string | null; size?: number }) {
  if (!src) {
    return (
      <Avatar shape="square" size={size} icon={<PictureOutlined />} style={{ background: '#f5f5f5', color: '#bbb' }} />
    );
  }
  return <Image src={src} width={size} height={size} style={{ objectFit: 'cover', borderRadius: 8 }} alt="" />;
}
